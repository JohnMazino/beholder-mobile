import 'package:flutter_test/flutter_test.dart';

import '../../support/app_lock_fakes.dart';

void main() {
  test('persists and verifies a PIN', () async {
    final store = testAppLockStore(iterations: 100);
    expect((await store.load()).enabled, isFalse);

    await store.setPin('123456');
    final loaded = await store.load();
    expect(loaded.enabled, isTrue);
    expect(loaded.pinSalt, isNotNull);
    expect(loaded.pinHash, isNotNull);
    expect(await store.verifyPin('123456'), isTrue);
    expect(await store.verifyPin('000000'), isFalse);

    await store.setPin('654321');
    expect(await store.verifyPin('123456'), isFalse);
    expect(await store.verifyPin('654321'), isTrue);
  });

  test('stores biometric and failure state, disables cleanly', () async {
    final store = testAppLockStore(iterations: 100);
    await store.setPin('123456');
    await store.setBiometricEnabled(true);
    final until = DateTime.utc(2026, 12, 19, 12);
    await store.saveFailures(3, until);

    var loaded = await store.load();
    expect(loaded.biometricEnabled, isTrue);
    expect(loaded.failedAttempts, 3);
    expect(loaded.lockoutUntil, until);

    await store.clearFailures();
    loaded = await store.load();
    expect(loaded.failedAttempts, 0);
    expect(loaded.lockoutUntil, isNull);

    await store.disable();
    loaded = await store.load();
    expect(loaded.enabled, isFalse);
    expect(loaded.biometricEnabled, isFalse);
  });
}
