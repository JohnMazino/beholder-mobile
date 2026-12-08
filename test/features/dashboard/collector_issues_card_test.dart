import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:beholder_mobile/core/models/metrics.dart';
import 'package:beholder_mobile/features/dashboard/collector_issues_card.dart';

void main() {
  testWidgets('shows core collector issues and hides optional unavailable', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: CollectorIssuesCard(
            status: CollectorStatus(
              cpu: 'error: no cpu data',
              docker: 'unavailable: no socket',
            ),
          ),
        ),
      ),
    );

    expect(find.text('Проблемы коллекторов'), findsOneWidget);
    expect(find.textContaining('CPU: error: no cpu data'), findsOneWidget);
    expect(find.textContaining('Docker'), findsNothing);
  });

  testWidgets('is empty when all collectors are fine', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: CollectorIssuesCard(
            status: CollectorStatus(cpu: 'ok', docker: 'unavailable: no'),
          ),
        ),
      ),
    );

    expect(find.text('Проблемы коллекторов'), findsNothing);
  });
}
