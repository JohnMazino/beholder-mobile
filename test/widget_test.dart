import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:beholder_mobile/app/app_lock_controller.dart';
import 'package:beholder_mobile/app/providers.dart';
import 'package:beholder_mobile/app/theme_controller.dart';
import 'package:beholder_mobile/core/models/server_profile.dart';
import 'package:beholder_mobile/main.dart';

import 'support/app_lock_fakes.dart';

class _StaticThemeModeController extends ThemeModeController {
  @override
  ThemeMode build() => ThemeMode.system;
}

void main() {
  testWidgets('shows the empty server list', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          themeModeProvider.overrideWith(_StaticThemeModeController.new),
          appLockStoreProvider.overrideWithValue(testAppLockStore()),
          platformSecurityProvider.overrideWithValue(FakePlatformSecurity()),
          serverListProvider.overrideWithValue(
            const AsyncValue.data(<ServerProfile>[]),
          ),
        ],
        child: const BeholderApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Нет серверов'), findsOneWidget);
    expect(find.text('Добавить сервер'), findsAtLeastNWidgets(1));
  });

  testWidgets('shows a saved server', (tester) async {
    final server = ServerProfile(
      id: 'srv_test',
      name: 'test-host',
      host: '192.0.2.10',
      port: 8787,
      serverVersion: '0.3.0',
      fingerprintHex: '00112233445566778899aabbccddeeff',
      createdAt: DateTime.utc(2026, 12, 8),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          themeModeProvider.overrideWith(_StaticThemeModeController.new),
          appLockStoreProvider.overrideWithValue(testAppLockStore()),
          platformSecurityProvider.overrideWithValue(FakePlatformSecurity()),
          serverListProvider.overrideWithValue(
            AsyncValue.data(<ServerProfile>[server]),
          ),
        ],
        child: const BeholderApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('test-host'), findsOneWidget);
    expect(find.textContaining('192.0.2.10:8787'), findsOneWidget);
  });
}
