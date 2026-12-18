import 'dart:convert';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'pin_hasher.dart';

class AppLockSettings {
  const AppLockSettings({
    required this.enabled,
    this.pinSalt,
    this.pinHash,
    this.iterations = 60000,
    this.biometricEnabled = false,
    this.failedAttempts = 0,
    this.lockoutUntil,
  });

  final bool enabled;
  final Uint8List? pinSalt;
  final Uint8List? pinHash;
  final int iterations;
  final bool biometricEnabled;
  final int failedAttempts;
  final DateTime? lockoutUntil;
}

abstract interface class KeyValueStore {
  Future<String?> read(String key);

  Future<void> write(String key, String value);

  Future<void> delete(String key);
}

class SecureKeyValueStore implements KeyValueStore {
  SecureKeyValueStore([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);
}

class AppLockStore {
  AppLockStore(this._storage, {PinHasher? hasher})
    : _hasher = hasher ?? const PinHasher();

  final KeyValueStore _storage;
  final PinHasher _hasher;

  static const _saltKey = 'beholder.lock.salt';
  static const _hashKey = 'beholder.lock.hash';
  static const _iterationsKey = 'beholder.lock.iterations';
  static const _biometricKey = 'beholder.lock.biometric';
  static const _failedAttemptsKey = 'beholder.lock.failed_attempts';
  static const _lockoutKey = 'beholder.lock.lockout_until';

  Future<AppLockSettings> load() async {
    final salt = await _readBytes(_saltKey);
    final hash = await _readBytes(_hashKey);
    final enabled =
        salt != null && hash != null && salt.isNotEmpty && hash.isNotEmpty;
    final iterations =
        int.tryParse(await _storage.read(_iterationsKey) ?? '') ??
        _hasher.iterations;
    final biometricEnabled = (await _storage.read(_biometricKey)) == 'true';
    final failedAttempts =
        int.tryParse(await _storage.read(_failedAttemptsKey) ?? '') ?? 0;
    final lockoutRaw = await _storage.read(_lockoutKey);
    DateTime? lockoutUntil;
    if (lockoutRaw != null && lockoutRaw.isNotEmpty) {
      lockoutUntil = DateTime.tryParse(lockoutRaw);
    }

    return AppLockSettings(
      enabled: enabled,
      pinSalt: salt,
      pinHash: hash,
      iterations: iterations,
      biometricEnabled: enabled && biometricEnabled,
      failedAttempts: failedAttempts < 0 ? 0 : failedAttempts,
      lockoutUntil: lockoutUntil,
    );
  }

  Future<void> setPin(String pin) async {
    final salt = _hasher.generateSalt();
    final iterations = _hasher.iterations;
    final keyLength = _hasher.keyLength;
    final hash = await Isolate.run(
      () => derivePinKey(pin, salt, iterations, keyLength),
    );

    await _storage.write(_saltKey, base64Encode(salt));
    await _storage.write(_hashKey, base64Encode(hash));
    await _storage.write(_iterationsKey, '$iterations');
    await clearFailures();
  }

  Future<bool> verifyPin(String pin) async {
    final salt = await _readBytes(_saltKey);
    final expected = await _readBytes(_hashKey);
    if (salt == null || expected == null || salt.isEmpty || expected.isEmpty) {
      return false;
    }
    final iterations =
        int.tryParse(await _storage.read(_iterationsKey) ?? '') ??
        _hasher.iterations;
    final keyLength = expected.length;
    final derived = await Isolate.run(
      () => derivePinKey(pin, salt, iterations, keyLength),
    );
    return constantTimeEquals(derived, expected);
  }

  Future<void> setBiometricEnabled(bool enabled) {
    return _storage.write(_biometricKey, enabled ? 'true' : 'false');
  }

  Future<void> saveFailures(int attempts, DateTime? lockoutUntil) async {
    await _storage.write(_failedAttemptsKey, '$attempts');
    if (lockoutUntil == null) {
      await _storage.delete(_lockoutKey);
    } else {
      await _storage.write(_lockoutKey, lockoutUntil.toUtc().toIso8601String());
    }
  }

  Future<void> clearFailures() async {
    await _storage.delete(_failedAttemptsKey);
    await _storage.delete(_lockoutKey);
  }

  Future<void> disable() async {
    for (final key in [
      _saltKey,
      _hashKey,
      _iterationsKey,
      _biometricKey,
      _failedAttemptsKey,
      _lockoutKey,
    ]) {
      await _storage.delete(key);
    }
  }

  Future<Uint8List?> _readBytes(String key) async {
    final value = await _storage.read(key);
    if (value == null || value.isEmpty) return null;
    try {
      return base64Decode(value);
    } on FormatException {
      return null;
    }
  }
}
