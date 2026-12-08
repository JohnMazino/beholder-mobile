import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:beholder_mobile/core/models/metrics.dart';
import 'package:beholder_mobile/features/docker/docker_section.dart';

void main() {
  testWidgets('shows running containers', (tester) async {
    final docker = DockerInfo(
      available: true,
      containers: [
        ContainerInfo(
          id: 'abc',
          name: 'web',
          state: 'running',
          status: 'Up 2 hours',
          cpuPercent: 1.2,
          memPercent: 3.4,
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DockerSection(docker: docker, onOpen: () {}),
        ),
      ),
    );

    expect(find.text('Docker'), findsOneWidget);
    expect(find.text('web'), findsOneWidget);
    expect(find.textContaining('1 / 1'), findsOneWidget);
  });

  testWidgets('shows docker unavailable error', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DockerSection(
            docker: const DockerInfo(available: false, error: 'no socket'),
            onOpen: () {},
          ),
        ),
      ),
    );

    expect(find.textContaining('Docker недоступен'), findsOneWidget);
  });
}
