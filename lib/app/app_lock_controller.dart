import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/security/app_lock_store.dart';
import '../core/security/pin_hasher.dart';
import '../core/security/platform_security.dart';

final appLockStoreProvider = Provider<AppLockStore>((ref) {
  return AppLockStore(SecureKeyValueStore());
});

final platformSecurityProvider = Provider<PlatformSecurity>((ref) {
  return const PlatformSecurity();
});

final appLockControllerProvider =
    NotifierProvider<AppLockController, AppLockState>(AppLockController.new);

enum UnlockResult {
  success,
  wrongPin,
  lockedOut,
  biometricUnavailable,
  biometricFailed,
}

class AppLockState {
  const AppLockState({
    this.initialized = false,
    this.enabled = false,
    this.locked = false,
    this.biometricEnabled = false,
    this.biometricAvailable = false,
    this.failedAttempts = 0,
    this.lockoutUntil,
  });

  final bool initialized;
  final bool enabled;
  final bool locked;
  final bool biometricEnabled;
  final bool biometricAvailable;
  final int failedAttempts;
  final DateTime? lockoutUntil;

  static const _unset = Object();

  AppLockState copyWith({
    bool? initialized,
    bool? enabled,
    bool? locked,
    bool? biometricEnabled,
    bool? biometricAvailable,
    int? failedAttempts,
    Object? lockoutUntil = _unset,
  }) {
    return AppLockState(
      initialized: initialized ?? this.initialized,
      enabled: enabled ?? this.enabled,
      locked: locked ?? this.locked,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
      biometricAvailable: biometricAvailable ?? this.biometricAvailable,
      failedAttempts: failedAttempts ?? this.failedAttempts,
      lockoutUntil: identical(lockoutUntil, _unset)
          ? this.lockoutUntil
          : lockoutUntil as DateTime?,
    );
  }
}

class AppLockController extends Notifier<AppLockState> {
  late Future<void> _ready;
  bool _biometricInProgress = false;

  static const maxAttempts = 5;
  static const lockoutDuration = Duration(seconds: 30);

  AppLockStore get _store => ref.read(appLockStoreProvider);
  PlatformSecurity get _security => ref.read(platformSecurityProvider);

  @override
  AppLockState build() {
    _ready = _initialize();
    return const AppLockState();
  }

  Future<void> get ready => _ready;

  Future<void> _initialize() async {
    AppLockSettings settings;
    try {
      settings = await _store.load();
    } catch (_) {
      settings = const AppLockSettings(enabled: false);
    }

    var available = false;
    try {
      available = await _security.canAuthenticate();
    } catch (_) {
      available = false;
    }

    final now = DateTime.now();
    final lockoutUntil = settings.lockoutUntil;
    final activeLockout = lockoutUntil != null && now.isBefore(lockoutUntil);
    final expiredLockout = lockoutUntil != null && !activeLockout;
    if (settings.enabled && expiredLockout) {
      try {
        await _store.clearFailures();
      } catch (_) {
        // Best-effort cleanup.
      }
    }

    state = AppLockState(
      initialized: true,
      enabled: settings.enabled,
      locked: settings.enabled,
      biometricEnabled: settings.enabled && settings.biometricEnabled,
      biometricAvailable: available,
      failedAttempts: settings.enabled && !expiredLockout
          ? settings.failedAttempts
          : 0,
      lockoutUntil: activeLockout ? lockoutUntil : null,
    );

    try {
      await _security.setSecureScreen(settings.enabled);
    } catch (_) {
      // Screen protection is best-effort.
    }
  }

  Future<void> refreshBiometricAvailability() async {
    await _ready;
    try {
      final available = await _security.canAuthenticate();
      if (available != state.biometricAvailable) {
        state = state.copyWith(biometricAvailable: available);
      }
    } catch (_) {
      if (state.biometricAvailable) {
        state = state.copyWith(biometricAvailable: false);
      }
    }
  }

  Future<bool> enablePin(String pin) async {
    await _ready;
    if (!isValidPin(pin)) return false;
    try {
      await _store.setPin(pin);
    } catch (_) {
      return false;
    }
    state = state.copyWith(
      enabled: true,
      locked: false,
      failedAttempts: 0,
      lockoutUntil: null,
    );
    try {
      await _security.setSecureScreen(true);
    } catch (_) {
      // Screen protection is best-effort.
    }
    return true;
  }

  Future<bool> verifyPin(String pin) async {
    await _ready;
    if (!state.enabled || !isValidPin(pin)) return false;
    try {
      return await _store.verifyPin(pin);
    } catch (_) {
      return false;
    }
  }

  Future<bool> disableLock(String pin) async {
    await _ready;
    if (!state.enabled) return true;
    if (!isValidPin(pin)) return false;
    bool valid;
    try {
      valid = await _store.verifyPin(pin);
    } catch (_) {
      valid = false;
    }
    if (!valid) return false;

    try {
      await _store.disable();
    } catch (_) {
      return false;
    }
    state = state.copyWith(
      enabled: false,
      locked: false,
      biometricEnabled: false,
      failedAttempts: 0,
      lockoutUntil: null,
    );
    try {
      await _security.setSecureScreen(false);
    } catch (_) {
      // Screen protection is best-effort.
    }
    return true;
  }

  Future<bool> setBiometricEnabled(bool enabled) async {
    await _ready;
    if (!state.enabled) return false;
    if (enabled && !state.biometricAvailable) return false;
    try {
      await _store.setBiometricEnabled(enabled);
    } catch (_) {
      return false;
    }
    state = state.copyWith(biometricEnabled: enabled);
    return true;
  }

  Future<void> lock() async {
    await _ready;
    if (state.enabled) {
      state = state.copyWith(locked: true);
    }
  }

  /// Called from the app lifecycle observer when the app goes to background.
  void onBackground() {
    if (!state.initialized || !state.enabled || state.locked) return;
    if (_biometricInProgress) return;
    state = state.copyWith(locked: true);
  }

  Future<UnlockResult> unlockWithPin(String pin) async {
    await _ready;
    if (!state.enabled) {
      state = state.copyWith(locked: false);
      return UnlockResult.success;
    }

    final now = DateTime.now();
    final lockoutUntil = state.lockoutUntil;
    if (lockoutUntil != null) {
      if (now.isBefore(lockoutUntil)) return UnlockResult.lockedOut;
      await _resetFailures();
    }

    if (!isValidPin(pin)) return _recordFailure();

    bool valid;
    try {
      valid = await _store.verifyPin(pin);
    } catch (_) {
      valid = false;
    }
    if (valid) {
      await _resetFailures();
      state = state.copyWith(locked: false);
      return UnlockResult.success;
    }
    return _recordFailure();
  }

  Future<UnlockResult> _recordFailure() async {
    final attempts = state.failedAttempts + 1;
    if (attempts >= maxAttempts) {
      final until = DateTime.now().add(lockoutDuration);
      try {
        await _store.saveFailures(0, until);
      } catch (_) {
        // Best-effort persistence.
      }
      state = state.copyWith(failedAttempts: 0, lockoutUntil: until);
      return UnlockResult.lockedOut;
    }

    try {
      await _store.saveFailures(attempts, null);
    } catch (_) {
      // Best-effort persistence.
    }
    state = state.copyWith(failedAttempts: attempts);
    return UnlockResult.wrongPin;
  }

  Future<void> _resetFailures() async {
    try {
      await _store.clearFailures();
    } catch (_) {
      // Best-effort persistence.
    }
    state = state.copyWith(failedAttempts: 0, lockoutUntil: null);
  }

  Future<UnlockResult> unlockWithBiometric() async {
    await _ready;
    if (!state.enabled) {
      state = state.copyWith(locked: false);
      return UnlockResult.success;
    }
    if (!state.biometricEnabled || !state.biometricAvailable) {
      return UnlockResult.biometricUnavailable;
    }

    _biometricInProgress = true;
    try {
      final authenticated = await _security.authenticate(
        reason: 'Разблокируйте Beholder',
      );
      if (!authenticated) return UnlockResult.biometricFailed;
      await _resetFailures();
      state = state.copyWith(locked: false);
      return UnlockResult.success;
    } catch (_) {
      return UnlockResult.biometricFailed;
    } finally {
      _biometricInProgress = false;
    }
  }
}
