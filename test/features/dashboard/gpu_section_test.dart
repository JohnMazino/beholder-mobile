import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:beholder_mobile/core/models/metrics.dart';
import 'package:beholder_mobile/features/dashboard/gpu_section.dart';

void main() {
  testWidgets('shows GPU details', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: GpuSection(
            gpus: [
              GpuInfo(
                index: 0,
                vendor: 'nvidia',
                name: 'NVIDIA GeForce GTX 1080',
                busyPercent: 10,
                tempC: 50,
                memUsed: 1024,
                memTotal: 8192,
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('NVIDIA GeForce GTX 1080'), findsOneWidget);
    expect(find.text('10.0%'), findsOneWidget);
  });

  testWidgets('handles no GPUs', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: GpuSection(gpus: [])),
      ),
    );

    expect(find.text('GPU не обнаружен'), findsOneWidget);
  });
}
