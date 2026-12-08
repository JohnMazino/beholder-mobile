import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:beholder_mobile/core/models/history_point.dart';
import 'package:beholder_mobile/features/history/history_chart.dart';

List<HistoryPoint> _points() {
  final start = DateTime.utc(2026, 12, 8, 10);
  return [
    for (var index = 0; index < 6; index++)
      HistoryPoint(
        timestamp: start.add(Duration(minutes: index)),
        cpuPercent: 10.0 + index,
        memPercent: 20.0 + index,
        swapPercent: 0,
        diskPercent: 30.0 + index,
        netRxPerSec: 1000.0 * index,
        netTxPerSec: 500.0 * index,
        gpuPercent: index.isEven ? 25.0 : null,
      ),
  ];
}

void main() {
  testWidgets('renders every history metric', (tester) async {
    final points = _points();

    for (final metric in HistoryMetric.values) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                HistoryChart(points: points, metric: metric),
                HistoryLegend(metric: metric, points: points),
              ],
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.byType(HistoryChart), findsOneWidget);
    }
  });

  test('detects empty GPU and swap data', () {
    final points = _points();
    expect(HistoryMetric.gpu.hasData(points), isTrue);
    expect(HistoryMetric.swap.hasData(points), isFalse);
    expect(HistoryMetric.cpu.hasData(points), isTrue);
  });
}
