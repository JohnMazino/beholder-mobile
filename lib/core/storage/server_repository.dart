import 'dart:convert';

import 'package:drift/drift.dart';

import '../models/history_point.dart';
import '../models/metrics.dart';
import '../models/server_profile.dart';
import '../models/snapshot.dart';
import 'app_database.dart';
import 'token_store.dart';

class CachedSnapshot {
  const CachedSnapshot({required this.snapshot, required this.savedAt});

  final Snapshot snapshot;
  final DateTime savedAt;
}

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
        _db.snapshotCacheRecords,
      )..where((table) => table.serverId.equals(id))).go();
      await (_db.delete(
        _db.alertRecords,
      )..where((table) => table.serverId.equals(id))).go();
      await (_db.delete(
        _db.serverRecords,
      )..where((table) => table.id.equals(id))).go();
    });
    await _tokens.delete(id);
  }

  Future<void> saveSnapshotCache(String serverId, Snapshot snapshot) async {
    final json = snapshot.rawJson;
    if (json == null || json.isEmpty) return;
    await _db
        .into(_db.snapshotCacheRecords)
        .insertOnConflictUpdate(
          SnapshotCacheRecordsCompanion.insert(
            serverId: serverId,
            json: json,
            savedAt: DateTime.now().toUtc(),
          ),
        );
  }

  Future<CachedSnapshot?> cachedSnapshot(String serverId) async {
    final query = _db.select(_db.snapshotCacheRecords)
      ..where((table) => table.serverId.equals(serverId));
    final row = await query.getSingleOrNull();
    if (row == null) return null;
    try {
      final decoded = jsonDecode(row.json);
      if (decoded is! Map<String, dynamic>) return null;
      return CachedSnapshot(
        snapshot: Snapshot.fromJson(decoded),
        savedAt: row.savedAt,
      );
    } catch (_) {
      return null;
    }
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
            swapPercent: Value(snapshot.memory.swapPercent),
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

  /// Returns downsampled history for charts.
  ///
  /// SQLite stores drift's DateTime columns as Unix seconds. Grouping by a
  /// bucket keeps the payload small even for a 30-day range.
  Future<List<HistoryPoint>> historyPoints(
    String serverId, {
    required DateTime since,
    int maxPoints = 240,
  }) async {
    final now = DateTime.now().toUtc();
    final durationSeconds = now.difference(since.toUtc()).inSeconds;
    final bucketSeconds = (durationSeconds ~/ maxPoints)
        .clamp(10, 1 << 31)
        .toInt();

    final rows = await _db
        .customSelect(
          'SELECT CAST(timestamp / ? AS INTEGER) * ? AS bucket, '
          'AVG(cpu_percent) AS cpu, AVG(mem_percent) AS mem, '
          'AVG(swap_percent) AS swap, '
          'AVG(disk_percent) AS disk, AVG(net_rx_per_sec) AS rx, '
          'AVG(net_tx_per_sec) AS tx, AVG(gpu_percent) AS gpu '
          'FROM sample_records '
          'WHERE server_id = ? AND timestamp >= ? '
          'GROUP BY bucket ORDER BY bucket',
          variables: [
            Variable.withInt(bucketSeconds),
            Variable.withInt(bucketSeconds),
            Variable.withString(serverId),
            Variable.withDateTime(since.toUtc()),
          ],
        )
        .get();

    return rows
        .map(
          (row) => HistoryPoint(
            timestamp: DateTime.fromMillisecondsSinceEpoch(
              row.read<int>('bucket') * 1000,
              isUtc: true,
            ),
            cpuPercent: row.read<double?>('cpu') ?? 0,
            memPercent: row.read<double?>('mem') ?? 0,
            swapPercent: row.read<double?>('swap') ?? 0,
            diskPercent: row.read<double?>('disk') ?? 0,
            netRxPerSec: row.read<double?>('rx') ?? 0,
            netTxPerSec: row.read<double?>('tx') ?? 0,
            gpuPercent: row.read<double?>('gpu'),
          ),
        )
        .toList(growable: false);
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

  Future<void> renameServer(String id, String customName) {
    return (_db.update(_db.serverRecords)
          ..where((table) => table.id.equals(id)))
        .write(ServerRecordsCompanion(customName: Value(customName.trim())));
  }

  Future<void> updateFingerprint(String id, String fingerprintHex) {
    return (_db.update(_db.serverRecords)
          ..where((table) => table.id.equals(id)))
        .write(ServerRecordsCompanion(fingerprintHex: Value(fingerprintHex)));
  }

  Future<void> updateServerAddress(
    String id, {
    required String host,
    required int port,
  }) {
    return (_db.update(
      _db.serverRecords,
    )..where((table) => table.id.equals(id))).write(
      ServerRecordsCompanion(host: Value(host.trim()), port: Value(port)),
    );
  }

  Future<void> clearSamples(String serverId) {
    return (_db.delete(
      _db.sampleRecords,
    )..where((table) => table.serverId.equals(serverId))).go();
  }

  Future<void> clearAlerts(String serverId) {
    return (_db.delete(
      _db.alertRecords,
    )..where((table) => table.serverId.equals(serverId))).go();
  }

  /// Records new alert transitions and resolves alerts that disappeared or
  /// changed level/message. Returns immediately when nothing changed.
  Future<void> syncAlerts(
    String serverId,
    List<Alert> alerts,
    DateTime timestamp,
  ) async {
    if (serverId.isEmpty) return;
    await _db.transaction(() async {
      final activeRows =
          await (_db.select(_db.alertRecords)..where(
                (table) =>
                    table.serverId.equals(serverId) & table.resolvedAt.isNull(),
              ))
              .get();

      final current = <String, Alert>{
        for (final alert in alerts) alert.metric: alert,
      };
      final activeKeys = <String>{};

      for (final row in activeRows) {
        final alert = current[row.metric];
        // The message contains the current value and changes every snapshot.
        // The alert identity is metric + level, not the exact message.
        if (alert != null && alert.level == row.level) {
          activeKeys.add('${row.metric}|${row.level}');
          continue;
        }
        await (_db.update(_db.alertRecords)
              ..where((table) => table.id.equals(row.id)))
            .write(AlertRecordsCompanion(resolvedAt: Value(timestamp.toUtc())));
      }

      for (final alert in alerts) {
        final key = '${alert.metric}|${alert.level}';
        if (activeKeys.contains(key)) continue;
        await _db
            .into(_db.alertRecords)
            .insert(
              AlertRecordsCompanion.insert(
                serverId: serverId,
                timestamp: timestamp.toUtc(),
                level: alert.level,
                metric: alert.metric,
                message: alert.message,
              ),
            );
      }
    });
  }

  Stream<List<AlertRecord>> watchAlerts(
    String serverId, {
    bool activeOnly = false,
  }) {
    final query = _db.select(_db.alertRecords)
      ..where((table) => table.serverId.equals(serverId))
      ..orderBy([(table) => OrderingTerm.desc(table.timestamp)]);
    if (activeOnly) {
      query.where((table) => table.resolvedAt.isNull());
    }
    return query.watch();
  }

  Future<int> activeAlertCount(String serverId) async {
    final query = _db.selectOnly(_db.alertRecords)
      ..addColumns([_db.alertRecords.id.count()])
      ..where(
        _db.alertRecords.serverId.equals(serverId) &
            _db.alertRecords.resolvedAt.isNull(),
      );
    final row = await query.getSingle();
    return row.read(_db.alertRecords.id.count()) ?? 0;
  }
}
