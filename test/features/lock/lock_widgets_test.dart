import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:beholder_mobile/app/app_lock_controller.dart';
import 'package:beholder_mobile/core/security/app_lock_store.dart';
import 'package:beholder_mobile/core/security/pin_hasher.dart';
import 'package:beholder_mobile/features/lock/lock_screen.dart';
import 'package:beholder_mobile/features/lock/pin_keypad.dart';
import 'package:beholder_mobile/features/lock/pin_prompt_dialog.dart';

import '../../support/app_lock_fakes.dart';

void main() {
  testWidgets('PIN prompt returns six digits', (tester) async {
    String? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () async {
              result = await showDialog<String>(
                context: context,
                builder: (_) => const PinPromptDialog(title: 'PIN'),
              );
            },
            child: const Text('open'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('PIN'), findsOneWidget);

    for (final digit in ['1', '2', '3', '4', '5', '6']) {
      await tester.tap(find.byKey(ValueKey('pin-$digit')));
      await tester.pump();
    }
    await tester.pumpAndSettle();

    expect(result, '123456');
    expect(find.byType(PinPromptDialog), findsNothing);
  });

  testWidgets('keypad biometric and backspace buttons are tappable', (
    tester,
  ) async {
    var digits = '';
    var backspaces = 0;
    var biometrics = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: PinKeypad(
              onDigit: (digit) => digits += digit,
              onBackspace: () => backspaces++,
              onBiometric: () => biometrics++,
            ),
          ),
        ),
      ),
    );

    expect(find.byKey(const ValueKey('pin-biometric')), findsOneWidget);
    expect(find.byKey(const ValueKey('pin-backspace')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('pin-biometric')));
    await tester.tap(find.byKey(const ValueKey('pin-backspace')));
    await tester.tap(find.byKey(const ValueKey('pin-0')));

    expect(biometrics, 1);
    expect(backspaces, 1);
    expect(digits, '0');
  });

  testWidgets('lock screen does not require an Overlay ancestor', (
    tester,
  ) async {
    final store = AppLockStore(
      InMemoryKeyValueStore(),
      hasher: const PinHasher(iterations: 100),
    );
    await tester.runAsync(() => store.setPin('123456'));
    final container = ProviderContainer(
      overrides: [
        appLockStoreProvider.overrideWithValue(store),
        platformSecurityProvider.overrideWithValue(FakePlatformSecurity()),
      ],
    );
    addTearDown(container.dispose);
    final controller = container.read(appLockControllerProvider.notifier);
    await controller.ready;

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          // Mimics AppLockGate: the lock screen replaces the Navigator, so
          // there is no Overlay ancestor in the tree.
          builder: (context, child) => const LockScreen(),
          home: const SizedBox(),
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey('pin-0')), findsOneWidget);
    expect(find.byKey(const ValueKey('pin-backspace')), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('lock screen renders the keypad', (tester) async {
    final store = AppLockStore(
      InMemoryKeyValueStore(),
      hasher: const PinHasher(iterations: 100),
    );
    await tester.runAsync(() => store.setPin('123456'));
    final container = ProviderContainer(
      overrides: [
        appLockStoreProvider.overrideWithValue(store),
        platformSecurityProvider.overrideWithValue(FakePlatformSecurity()),
      ],
    );
    addTearDown(container.dispose);
    final controller = container.read(appLockControllerProvider.notifier);
    await controller.ready;

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: LockScreen()),
      ),
    );
    await tester.pump();

    expect(find.text('Введите PIN-код'), findsOneWidget);
    expect(find.byKey(const ValueKey('pin-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('pin-0')), findsOneWidget);
    expect(find.byKey(const ValueKey('pin-biometric')), findsNothing);

    // Dispose the screen so its lockout ticker is cancelled.
    await tester.pumpWidget(const SizedBox());
  });
}
