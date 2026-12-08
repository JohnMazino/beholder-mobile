import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:beholder_mobile/main.dart';

void main() {
  testWidgets('opens the pairing screen', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: BeholderApp()));

    expect(find.text('Добавить сервер'), findsOneWidget);
    expect(find.text('Или вставьте ссылку'), findsOneWidget);
  });
}
