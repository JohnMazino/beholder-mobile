import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide ConnectionState;

import 'package:beholder_mobile/app/connection_controller.dart';
import 'package:beholder_mobile/app/providers.dart';
import 'package:beholder_mobile/core/models/agent_info.dart';
import 'package:beholder_mobile/core/models/metrics.dart';
import 'package:beholder_mobile/core/models/server_profile.dart';
import 'package:beholder_mobile/core/models/snapshot.dart';
import 'package:beholder_mobile/features/dashboard/cpu_screen.dart';
import 'package:beholder_mobile/features/dashboard/gpu_screen.dart';

class _FakeConnection extends ConnectionController {
  _FakeConnection(this._initial);

  final ConnectionState _initial;

  @override
  ConnectionState build() => _initial;
}

ConnectionConnected _stateWith(Snapshot snapshot) {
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
    snapshot: snapshot,
    host: '192.0.2.10',
    port: 8787,
  );
}

Widget _app(Widget child, Snapshot snapshot) {
  return ProviderScope(
    overrides: [
      connectionControllerProvider.overrideWith(
        () => _FakeConnection(_stateWith(snapshot)),
      ),
    ],
    child: MaterialApp(home: child),
  );
}

void main() {
  testWidgets('shows detailed CPU information', (tester) async {
    final snapshot = Snapshot(
      timestamp: DateTime.utc(2026, 12, 8, 10),
      server: const ServerInfo(id: 'srv_test'),
      cpu: const CpuInfo(
        model: 'Test CPU',
        usagePercent: 42,
        perCore: [10, 20, 30, 40],
        load: [0.5, 1.0, 1.5],
        tempC: 55,
      ),
    );

    await tester.pumpWidget(_app(const CpuScreen(), snapshot));

    expect(find.text('CPU'), findsOneWidget);
    expect(find.text('Test CPU'), findsOneWidget);
    expect(find.text('42.0%'), findsOneWidget);
    expect(find.text('По ядрам'), findsOneWidget);
    expect(find.text('CPU 0'), findsOneWidget);
  });

  testWidgets('shows detailed GPU information', (tester) async {
    final snapshot = Snapshot(
      timestamp: DateTime.utc(2026, 12, 8, 10),
      server: const ServerInfo(id: 'srv_test'),
      gpus: const [
        GpuInfo(
          index: 0,
          vendor: 'nvidia',
          name: 'NVIDIA GeForce GTX 1080',
          busyPercent: 12,
          tempC: 50,
          memUsed: 1024,
          memTotal: 8192,
        ),
      ],
    );

    await tester.pumpWidget(_app(const GpuScreen(), snapshot));

    expect(find.text('NVIDIA GeForce GTX 1080'), findsOneWidget);
    expect(find.text('Температура: '), findsOneWidget);
    expect(find.textContaining('VRAM:'), findsOneWidget);
  });
}
