import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:beholder_mobile/app/app_lock_controller.dart';
import 'package:beholder_mobile/core/security/app_lock_store.dart';
import 'package:beholder_mobile/core/security/pin_hasher.dart';

import '../support/app_lock_fakes.dart';

void main() {
  late ProviderContainer container;
  late FakePlatformSecurity security;
  late AppLockController controller;

  Future<void> create({bool available = true}) async {
    security = FakePlatformSecurity(available: available);
    final store = AppLockStore(
      InMemoryKeyValueStore(),
      hasher: const PinHasher(iterations: 100),
    );
    container = ProviderContainer(
      overrides: [
        appLockStoreProvider.overrideWithValue(store),
        platformSecurityProvider.overrideWithValue(security),
      ],
    );
    controller = container.read(appLockControllerProvider.notifier);
    await controller.ready;
  }

  tearDown(() => container.dispose());

  test('enables, locks and unlocks with PIN', () async {
    await create();
    expect(container.read(appLockControllerProvider).initialized, isTrue);
    expect(container.read(appLockControllerProvider).enabled, isFalse);
    expect(container.read(appLockControllerProvider).locked, isFalse);

    expect(await controller.enablePin('12345'), isFalse);
    expect(await controller.enablePin('123456'), isTrue);
    expect(container.read(appLockControllerProvider).enabled, isTrue);
    expect(security.secureScreen, isTrue);

    await controller.lock();
    expect(container.read(appLockControllerProvider).locked, isTrue);
    expect(await controller.unlockWithPin('000000'), UnlockResult.wrongPin);
    expect(container.read(appLockControllerProvider).failedAttempts, 1);
    expect(await controller.unlockWithPin('123456'), UnlockResult.success);
    expect(container.read(appLockControllerProvider).locked, isFalse);
    expect(container.read(appLockControllerProvider).failedAttempts, 0);
  });

  test('locks out after five failed attempts', () async {
    await create();
    await controller.enablePin('123456');
    await controller.lock();

    for (var attempt = 0; attempt < 4; attempt++) {
      expect(await controller.unlockWithPin('000000'), UnlockResult.wrongPin);
    }
    expect(await controller.unlockWithPin('000000'), UnlockResult.lockedOut);
    final state = container.read(appLockControllerProvider);
    expect(state.lockoutUntil, isNotNull);
    expect(await controller.unlockWithPin('123456'), UnlockResult.lockedOut);
  });

  test('unlocks with biometrics and reports failures', () async {
    await create(available: true);
    await controller.enablePin('123456');
    expect(await controller.setBiometricEnabled(true), isTrue);
    await controller.lock();

    security.authenticateResult = true;
    expect(await controller.unlockWithBiometric(), UnlockResult.success);
    expect(security.authenticateCalls, 1);
    expect(container.read(appLockControllerProvider).locked, isFalse);

    await controller.lock();
    security.authenticateResult = false;
    expect(
      await controller.unlockWithBiometric(),
      UnlockResult.biometricFailed,
    );
    expect(container.read(appLockControllerProvider).locked, isTrue);
  });

  test('biometric cannot be enabled when unavailable', () async {
    await create(available: false);
    await controller.enablePin('123456');
    expect(await controller.setBiometricEnabled(true), isFalse);
    expect(container.read(appLockControllerProvider).biometricEnabled, isFalse);
  });

  test('loads an existing lock and disables it with the PIN', () async {
    final store = AppLockStore(
      InMemoryKeyValueStore(),
      hasher: const PinHasher(iterations: 100),
    );
    await store.setPin('123456');
    final other = ProviderContainer(
      overrides: [
        appLockStoreProvider.overrideWithValue(store),
        platformSecurityProvider.overrideWithValue(FakePlatformSecurity()),
      ],
    );
    addTearDown(other.dispose);
    final otherController = other.read(appLockControllerProvider.notifier);
    await otherController.ready;

    var state = other.read(appLockControllerProvider);
    expect(state.enabled, isTrue);
    expect(state.locked, isTrue);
    expect(await otherController.disableLock('000000'), isFalse);
    expect(other.read(appLockControllerProvider).enabled, isTrue);

    expect(await otherController.disableLock('123456'), isTrue);
    state = other.read(appLockControllerProvider);
    expect(state.enabled, isFalse);
    expect(state.locked, isFalse);
  });
}
