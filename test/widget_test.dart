import 'package:flutter_test/flutter_test.dart';

import 'package:beholder_mobile/main.dart';

void main() {
  testWidgets('renders the empty server state', (WidgetTester tester) async {
    await tester.pumpWidget(const BeholderApp());

    expect(find.text('Beholder Mobile'), findsOneWidget);
    expect(find.text('Добавить сервер'), findsOneWidget);
  });
}
