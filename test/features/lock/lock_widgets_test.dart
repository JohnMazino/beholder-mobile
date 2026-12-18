import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:beholder_mobile/app/app_lock_controller.dart';
import 'package:beholder_mobile/core/security/app_lock_store.dart';
import 'package:beholder_mobile/core/security/pin_hasher.dart';
import 'package:beholder_mobile/features/lock/lock_screen.dart';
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
