import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:beholder_mobile/core/models/metrics.dart';
import 'package:beholder_mobile/core/models/snapshot.dart';
import 'package:beholder_mobile/core/storage/app_database.dart';
import 'package:beholder_mobile/core/storage/server_repository.dart';
import 'package:beholder_mobile/core/storage/token_store.dart';

class InMemoryTokenStore implements TokenStore {
  final Map<String, String> values = {};

  @override
  Future<void> save(String serverId, String token) async {
    values[serverId] = token;
  }

  @override
  Future<String?> read(String serverId) async => values[serverId];

  @override
  Future<void> delete(String serverId) async {
    values.remove(serverId);
  }
}

void main() {
  late AppDatabase database;
  late InMemoryTokenStore tokens;
  late ServerRepository repository;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
    tokens = InMemoryTokenStore();
    repository = ServerRepository(database, tokens);
  });

  tearDown(() => database.close());

  test('saves, selects and revokes a server', () async {
    await repository.saveServer(
      id: 'srv_one',
      name: 'one',
      host: '192.0.2.10',
      port: 8787,
      fingerprintHex: '00112233445566778899aabbccddeeff',
      serverVersion: '0.3.0',
      token: 'token-one',
    );

    final servers = await repository.listServers();
    expect(servers, hasLength(1));
    expect(servers.first.id, 'srv_one');
    expect(servers.first.selected, isTrue);
    expect(await repository.tokenForServer('srv_one'), 'token-one');
    expect(await repository.selectedServer(), isNotNull);

    await repository.deleteServer('srv_one');
    expect(await repository.listServers(), isEmpty);
    expect(await repository.tokenForServer('srv_one'), isNull);
  });

  test('keeps only one selected server', () async {
    await repository.saveServer(
      id: 'srv_one',
      name: 'one',
      host: '192.0.2.10',
      port: 8787,
      fingerprintHex: '00112233445566778899aabbccddeeff',
      serverVersion: '0.3.0',
      token: 'token-one',
    );
    await repository.saveServer(
      id: 'srv_two',
      name: 'two',
      host: '192.0.2.11',
      port: 8787,
      fingerprintHex: 'ffeeddccbbaa99887766554433221100',
      serverVersion: '0.3.0',
      token: 'token-two',
    );

    await repository.selectServer('srv_two');

    final servers = await repository.listServers();
    expect(servers.where((server) => server.selected), hasLength(1));
    expect(servers.singleWhere((server) => server.selected).id, 'srv_two');
  });

  test('stores history samples', () async {
    await repository.saveServer(
      id: 'srv_one',
      name: 'one',
      host: '192.0.2.10',
      port: 8787,
      fingerprintHex: '00112233445566778899aabbccddeeff',
      serverVersion: '0.3.0',
      token: 'token-one',
    );

    await repository.saveSample(
      Snapshot(
        timestamp: DateTime.utc(2026, 12, 8, 10),
        server: const ServerInfo(id: 'srv_one'),
      ),
    );

    final samples = await repository.history(
      'srv_one',
      since: DateTime.utc(2026, 12, 8, 9),
    );
    expect(samples, hasLength(1));
    expect(samples.first.serverId, 'srv_one');
  });

  test('aggregates history points', () async {
    await repository.saveServer(
      id: 'srv_one',
      name: 'one',
      host: '192.0.2.10',
      port: 8787,
      fingerprintHex: '00112233445566778899aabbccddeeff',
      serverVersion: '0.3.0',
      token: 'token-one',
    );

    final now = DateTime.now().toUtc();
    Future<void> save(DateTime timestamp, double cpu) {
      return repository.saveSample(
        Snapshot(
          timestamp: timestamp,
          server: const ServerInfo(id: 'srv_one'),
          cpu: CpuInfo(usagePercent: cpu),
          memory: const MemoryInfo(usedPercent: 50, swapPercent: 25),
          disks: const [DiskInfo(usedPercent: 40)],
        ),
      );
    }

    await save(now.subtract(const Duration(minutes: 50)), 10);
    await save(now.subtract(const Duration(minutes: 30)), 20);
    await save(now.subtract(const Duration(minutes: 10)), 30);

    final points = await repository.historyPoints(
      'srv_one',
      since: now.subtract(const Duration(hours: 1)),
      maxPoints: 10,
    );

    expect(points, isNotEmpty);
    expect(points.last.cpuPercent, greaterThan(0));
    expect(points.last.memPercent, 50);
    expect(points.last.swapPercent, 25);
    expect(points.last.diskPercent, 40);
  });

  test('caches and restores the last snapshot', () async {
    await repository.saveServer(
      id: 'srv_one',
      name: 'one',
      host: '192.0.2.10',
      port: 8787,
      fingerprintHex: '00112233445566778899aabbccddeeff',
      serverVersion: '0.3.0',
      token: 'token-one',
    );

    final snapshot = Snapshot.fromJson({
      'timestamp': DateTime.utc(2026, 12, 8, 10).toIso8601String(),
      'server': {'id': 'srv_one', 'name': 'one'},
      'cpu': {'usage_percent': 12.5},
      'memory': {'used_percent': 40.0},
    });

    await repository.saveSnapshotCache('srv_one', snapshot);
    final cached = await repository.cachedSnapshot('srv_one');

    expect(cached, isNotNull);
    expect(cached!.snapshot.cpu.usagePercent, 12.5);
    expect(cached.snapshot.memory.usedPercent, 40);
    expect(cached.savedAt, isNotNull);

    await repository.deleteServer('srv_one');
    expect(await repository.cachedSnapshot('srv_one'), isNull);
  });

  test('records and resolves alert history', () async {
    await repository.saveServer(
      id: 'srv_one',
      name: 'one',
      host: '192.0.2.10',
      port: 8787,
      fingerprintHex: '00112233445566778899aabbccddeeff',
      serverVersion: '0.3.0',
      token: 'token-one',
    );

    final start = DateTime.utc(2026, 12, 8, 10);
    const critical = Alert(
      level: 'critical',
      metric: 'cpu',
      message: 'CPU 95%',
    );

    await repository.syncAlerts('srv_one', [critical], start);
    var alerts = await repository.watchAlerts('srv_one').first;
    expect(alerts, hasLength(1));
    expect(alerts.first.resolvedAt, isNull);
    expect(await repository.activeAlertCount('srv_one'), 1);

    // The same alert must not be duplicated on every snapshot, even when the
    // value inside the message changes.
    await repository.syncAlerts('srv_one', const [
      Alert(level: 'critical', metric: 'cpu', message: 'CPU 96%'),
    ], start.add(const Duration(seconds: 2)));
    alerts = await repository.watchAlerts('srv_one').first;
    expect(alerts, hasLength(1));

    await repository.syncAlerts(
      'srv_one',
      const [],
      start.add(const Duration(seconds: 10)),
    );
    alerts = await repository.watchAlerts('srv_one').first;
    expect(alerts, hasLength(1));
    expect(alerts.first.resolvedAt, isNotNull);
    expect(await repository.activeAlertCount('srv_one'), 0);

    await repository.syncAlerts('srv_one', const [
      Alert(level: 'warn', metric: 'memory', message: 'MEM 80%'),
    ], start.add(const Duration(seconds: 20)));
    expect(await repository.activeAlertCount('srv_one'), 1);
  });

  test('renames a server and edits its address', () async {
    await repository.saveServer(
      id: 'srv_one',
      name: 'one',
      host: '192.0.2.10',
      port: 8787,
      fingerprintHex: '00112233445566778899aabbccddeeff',
      serverVersion: '0.3.0',
      token: 'token-one',
    );

    await repository.renameServer('srv_one', 'Home');
    await repository.updateServerAddress(
      'srv_one',
      host: '10.0.0.5',
      port: 9000,
    );

    final server = (await repository.listServers()).single;
    expect(server.displayName, 'Home');
    expect(server.name, 'one');
    expect(server.host, '10.0.0.5');
    expect(server.port, 9000);
  });
}
