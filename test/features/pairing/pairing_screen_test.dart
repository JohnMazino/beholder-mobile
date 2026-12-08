import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:beholder_mobile/features/pairing/pairing_screen.dart';

void main() {
  const validPayload =
      'bh1:AgB_AAABIlMMc3J2X2RmZDdhODc4EJnMYo__CfqioGb90-qWzlOu9uRLanVggqf-Nnwsfcnx';

  testWidgets('shows camera fallback and manual input', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: PairingScreen(cameraEnabled: false)),
      ),
    );

    expect(find.text('Добавить сервер'), findsOneWidget);
    expect(find.text('Или вставьте ссылку'), findsOneWidget);
    expect(find.text('Подключиться'), findsOneWidget);
    expect(find.text('Сканирование камерой'), findsOneWidget);
  });

  testWidgets('parses a pasted payload and shows the server sheet', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: PairingScreen(cameraEnabled: false)),
      ),
    );

    await tester.enterText(find.byType(TextField), validPayload);
    await tester.pump();
    await tester.tap(find.text('Подключиться'));
    await tester.pumpAndSettle();

    expect(find.text('Сервер найден'), findsOneWidget);
    expect(find.text('127.0.0.1:8787'), findsOneWidget);
    expect(find.text('srv_dfd7a878'), findsOneWidget);
  });
}
