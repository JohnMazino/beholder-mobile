import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_lock_controller.dart';
import 'pin_keypad.dart';

class LockScreen extends ConsumerStatefulWidget {
  const LockScreen({super.key});

  @override
  ConsumerState<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends ConsumerState<LockScreen>
    with WidgetsBindingObserver {
  String _pin = '';
  String? _message;
  bool _verifying = false;
  bool _biometricBusy = false;
  bool _autoBiometricTried = false;
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        final lockout = ref.read(appLockControllerProvider).lockoutUntil;
        if (lockout != null && !DateTime.now().isBefore(lockout)) {
          _message = null;
        }
      });
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _tryAutoBiometric());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _tryAutoBiometric());
    }
  }

  Future<void> _tryAutoBiometric() async {
    if (!mounted || _autoBiometricTried) return;
    final lock = ref.read(appLockControllerProvider);
    if (!lock.enabled || !lock.biometricEnabled || !lock.biometricAvailable) {
      return;
    }
    if (WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
      return;
    }
    _autoBiometricTried = true;
    await _authenticateBiometric(auto: true);
  }

  Future<void> _authenticateBiometric({bool auto = false}) async {
    if (_biometricBusy || _verifying) return;
    setState(() {
      _biometricBusy = true;
      if (!auto) _message = null;
    });
    final result = await ref
        .read(appLockControllerProvider.notifier)
        .unlockWithBiometric();
    if (!mounted) return;
    setState(() {
      _biometricBusy = false;
      if (result == UnlockResult.biometricFailed && !auto) {
        _message = 'Отпечаток не распознан';
      } else if (result == UnlockResult.biometricUnavailable) {
        _message = 'Отпечаток недоступен';
      }
    });
  }

  void _onDigit(String digit) {
    if (_verifying || _pin.length >= 6) return;
    final lock = ref.read(appLockControllerProvider);
    if (_lockoutActive(lock)) return;
    setState(() {
      _pin += digit;
      _message = null;
    });
    if (_pin.length == 6) {
      _submit();
    }
  }

  void _onBackspace() {
    if (_verifying || _pin.isEmpty) return;
    setState(() {
      _pin = _pin.substring(0, _pin.length - 1);
      _message = null;
    });
  }

  Future<void> _submit() async {
    final pin = _pin;
    setState(() {
      _verifying = true;
      _message = null;
    });

    final result = await ref
        .read(appLockControllerProvider.notifier)
        .unlockWithPin(pin);
    if (!mounted) return;

    final lock = ref.read(appLockControllerProvider);
    setState(() {
      _verifying = false;
      if (result != UnlockResult.success) {
        _pin = '';
      }
      switch (result) {
        case UnlockResult.wrongPin:
          final left = AppLockController.maxAttempts - lock.failedAttempts;
          _message = left > 0
              ? 'Неверный PIN. Осталось попыток: $left'
              : 'Неверный PIN';
        case UnlockResult.lockedOut:
          _message = 'Слишком много попыток';
        case _:
          break;
      }
    });
  }

  bool _lockoutActive(AppLockState lock) {
    final until = lock.lockoutUntil;
    return until != null && DateTime.now().isBefore(until);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lock = ref.watch(appLockControllerProvider);
    final lockoutUntil = lock.lockoutUntil;
    final now = DateTime.now();
    final lockoutRemaining = lockoutUntil != null && lockoutUntil.isAfter(now)
        ? lockoutUntil.difference(now)
        : Duration.zero;
    final lockedOut = lockoutRemaining > Duration.zero;
    final showBiometric = lock.biometricEnabled && lock.biometricAvailable;
    final keypadEnabled = !_verifying && !lockedOut;

    final String message;
    if (lockedOut) {
      final seconds = lockoutRemaining.inSeconds + 1;
      message = 'Слишком много попыток. Повторите через $seconds с.';
    } else {
      message = _message ?? '';
    }

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.lock_outline,
                    size: 48,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(height: 8),
                  Text('Beholder', style: theme.textTheme.headlineMedium),
                  const SizedBox(height: 4),
                  Text(
                    'Введите PIN-код',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 24),
                  PinDots(
                    length: 6,
                    filled: _pin.length,
                    error: message.isNotEmpty || lockedOut,
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 22,
                    child: Text(
                      message,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.error,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  PinKeypad(
                    onDigit: _onDigit,
                    onBackspace: _onBackspace,
                    onBiometric: showBiometric
                        ? () => _authenticateBiometric()
                        : null,
                    enabled: keypadEnabled,
                    biometricEnabled: !_verifying,
                    biometricBusy: _biometricBusy,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
