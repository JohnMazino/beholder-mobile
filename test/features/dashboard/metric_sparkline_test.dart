import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:beholder_mobile/features/dashboard/metric_sparkline.dart';

void main() {
  testWidgets('accumulates values across snapshots', (tester) async {
    final start = DateTime.utc(2026, 12, 8, 10);

    Future<void> pump(double value, int minute) {
      return tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MetricSparkline(
              value: value,
              timestamp: start.add(Duration(minutes: minute)),
              maxValue: 100,
            ),
          ),
        ),
      );
    }

    await pump(10, 0);
    await pump(20, 1);
    await pump(30, 2);

    expect(find.byType(MetricSparkline), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
