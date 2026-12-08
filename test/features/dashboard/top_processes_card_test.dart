import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:beholder_mobile/core/models/metrics.dart';
import 'package:beholder_mobile/features/dashboard/top_processes_card.dart';

void main() {
  testWidgets('shows processes and switches sorting', (tester) async {
    const processes = [
      ProcessInfo(
        pid: 11,
        name: 'alpha',
        cpuPercent: 50,
        memoryPercent: 5,
        rssBytes: 1024,
      ),
      ProcessInfo(
        pid: 22,
        name: 'beta',
        cpuPercent: 5,
        memoryPercent: 40,
        rssBytes: 2048,
      ),
    ];

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: TopProcessesCard(processes: processes)),
      ),
    );

    expect(find.text('Процессы'), findsOneWidget);
    expect(find.text('alpha'), findsOneWidget);
    expect(find.text('beta'), findsOneWidget);
    expect(find.textContaining('pid 11'), findsOneWidget);

    await tester.tap(find.text('RAM'));
    await tester.pumpAndSettle();

    expect(find.text('beta'), findsOneWidget);
  });

  testWidgets('is hidden when there are no processes', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: TopProcessesCard(processes: [])),
      ),
    );

    expect(find.text('Процессы'), findsNothing);
  });
}
