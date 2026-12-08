import 'package:drift/drift.dart';

import '../models/server_profile.dart';
import '../models/snapshot.dart';
import 'app_database.dart';
import 'token_store.dart';

class ServerRepository {
  ServerRepository(this._db, this._tokens);

  final AppDatabase _db;
  final TokenStore _tokens;

  Stream<List<ServerProfile>> watchServers() {
    return _db
        .select(_db.serverRecords)
        .watch()
        .map((records) => records.map(ServerProfile.fromRecord).toList());
  }

  Future<List<ServerProfile>> listServers() async {
    final records = await _db.select(_db.serverRecords).get();
    return records.map(ServerProfile.fromRecord).toList();
  }

  Future<ServerProfile?> selectedServer() async {
    final query = _db.select(_db.serverRecords)
      ..where((table) => table.selected.equals(true));
    final record = await query.getSingleOrNull();
    return record == null ? null : ServerProfile.fromRecord(record);
  }

  Future<void> saveServer({
    required String id,
    required String name,
    required String host,
    required int port,
    required String fingerprintHex,
    required String serverVersion,
    required String token,
    String publicHost = '',
    String mdnsName = '',
  }) async {
    final now = DateTime.now().toUtc();
    final existing = await (_db.select(
      _db.serverRecords,
    )..where((table) => table.id.equals(id))).getSingleOrNull();

    if (existing == null) {
      await _db
          .into(_db.serverRecords)
          .insert(
            ServerRecordsCompanion.insert(
              id: id,
              name: name,
              host: host,
              port: port,
              publicHost: Value(publicHost),
              mdnsName: Value(mdnsName),
              fingerprintHex: fingerprintHex,
              createdAt: now,
              serverVersion: Value(serverVersion),
              lastSeen: Value(now),
            ),
          );
    } else {
      await (_db.update(
        _db.serverRecords,
      )..where((table) => table.id.equals(id))).write(
        ServerRecordsCompanion(
          name: Value(name),
          host: Value(host),
          port: Value(port),
          publicHost: Value(publicHost),
          mdnsName: Value(mdnsName),
          fingerprintHex: Value(fingerprintHex),
          serverVersion: Value(serverVersion),
          lastSeen: Value(now),
        ),
      );
    }

    await _tokens.save(id, token);

    if (await selectedServer() == null) {
      await selectServer(id);
    }
  }

  Future<void> selectServer(String id) async {
    await _db.transaction(() async {
      await _db
          .update(_db.serverRecords)
          .write(const ServerRecordsCompanion(selected: Value(false)));
      await (_db.update(_db.serverRecords)
            ..where((table) => table.id.equals(id)))
          .write(const ServerRecordsCompanion(selected: Value(true)));
    });
  }

  Future<void> deleteServer(String id) async {
    await _db.transaction(() async {
      await (_db.delete(
        _db.sampleRecords,
      )..where((table) => table.serverId.equals(id))).go();
      await (_db.delete(
        _db.serverRecords,
      )..where((table) => table.id.equals(id))).go();
    });
    await _tokens.delete(id);
  }

  Future<String?> tokenForServer(String id) => _tokens.read(id);

  Future<void> saveSample(Snapshot snapshot) async {
    final serverId = snapshot.server.id;
    if (serverId.isEmpty) return;

    await _db
        .into(_db.sampleRecords)
        .insert(
          SampleRecordsCompanion.insert(
            serverId: serverId,
            timestamp: snapshot.timestamp.toUtc(),
            cpuPercent: snapshot.cpu.usagePercent,
            memPercent: snapshot.memory.usedPercent,
            diskPercent: snapshot.maxDiskUsedPercent,
            netRxPerSec: snapshot.totalNetworkRxPerSec,
            netTxPerSec: snapshot.totalNetworkTxPerSec,
            gpuPercent: Value(snapshot.primaryGpu?.busyPercent),
            gpuTempC: Value(snapshot.primaryGpu?.tempC),
            status: snapshot.status,
          ),
        );
  }

  Future<List<SampleRecord>> history(
    String serverId, {
    required DateTime since,
    int limit = 5000,
  }) {
    final query = _db.select(_db.sampleRecords)
      ..where(
        (table) =>
            table.serverId.equals(serverId) &
            table.timestamp.isBiggerOrEqualValue(since.toUtc()),
      )
      ..orderBy([(table) => OrderingTerm.asc(table.timestamp)])
      ..limit(limit);
    return query.get();
  }

  Future<void> pruneSamplesBefore(DateTime before) {
    return (_db.delete(
          _db.sampleRecords,
        )..where((table) => table.timestamp.isSmallerThanValue(before.toUtc())))
        .go();
  }

  Future<void> updateLastSeen(String id, DateTime timestamp) {
    return (_db.update(_db.serverRecords)
          ..where((table) => table.id.equals(id)))
        .write(ServerRecordsCompanion(lastSeen: Value(timestamp.toUtc())));
  }
}
