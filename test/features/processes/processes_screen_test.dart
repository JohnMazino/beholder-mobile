import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide ConnectionState;

import 'package:beholder_mobile/app/connection_controller.dart';
import 'package:beholder_mobile/app/providers.dart';
import 'package:beholder_mobile/core/models/agent_info.dart';
import 'package:beholder_mobile/core/models/metrics.dart';
import 'package:beholder_mobile/core/models/server_profile.dart';
import 'package:beholder_mobile/core/models/snapshot.dart';
import 'package:beholder_mobile/features/processes/processes_screen.dart';

class _FakeConnection extends ConnectionController {
  _FakeConnection(this._initial);

  final ConnectionState _initial;

  @override
  ConnectionState build() => _initial;
}

ConnectionConnected _stateWith(List<ProcessInfo> processes) {
  final profile = ServerProfile(
    id: 'srv_test',
    name: 'test-host',
    host: '192.0.2.10',
    port: 8787,
    serverVersion: '0.3.0',
    fingerprintHex: '00112233445566778899aabbccddeeff',
    createdAt: DateTime.utc(2026, 12, 8),
  );
  return ConnectionConnected(
    server: profile,
    info: const AgentInfo(),
    snapshot: Snapshot(
      timestamp: DateTime.utc(2026, 12, 8, 10),
      server: const ServerInfo(id: 'srv_test'),
      processes: processes,
    ),
    host: '192.0.2.10',
    port: 8787,
  );
}

Widget _app(ConnectionState state) {
  return ProviderScope(
    overrides: [
      connectionControllerProvider.overrideWith(() => _FakeConnection(state)),
    ],
    child: const MaterialApp(home: ProcessesScreen()),
  );
}

void main() {
  testWidgets('shows all processes, not only the first five', (tester) async {
    final processes = [
      for (var index = 0; index < 8; index++)
        ProcessInfo(
          pid: 100 + index,
          name: 'process-$index',
          cpuPercent: index.toDouble(),
          memoryPercent: 1,
          rssBytes: 1024,
          commandLine: '/usr/bin/process-$index',
        ),
    ];

    await tester.pumpWidget(_app(_stateWith(processes)));

    expect(find.text('Процессы (8)'), findsOneWidget);
    expect(find.textContaining('process-7'), findsAtLeastNWidgets(1));
  });

  testWidgets('filters processes by name', (tester) async {
    const processes = [
      ProcessInfo(pid: 1, name: 'alpha', cpuPercent: 10),
      ProcessInfo(pid: 2, name: 'beta', cpuPercent: 20),
    ];

    await tester.pumpWidget(_app(_stateWith(processes)));
    await tester.enterText(find.byType(TextField), 'beta');
    await tester.pump();

    expect(find.text('beta · pid 2'), findsOneWidget);
    expect(find.textContaining('alpha'), findsNothing);
  });
}
