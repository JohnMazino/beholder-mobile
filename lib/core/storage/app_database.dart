import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

class ServerRecords extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get customName => text().withDefault(const Constant(''))();
  TextColumn get host => text()();
  IntColumn get port => integer()();
  TextColumn get publicHost => text().withDefault(const Constant(''))();
  TextColumn get mdnsName => text().withDefault(const Constant(''))();
  TextColumn get serverVersion => text().withDefault(const Constant(''))();
  TextColumn get fingerprintHex => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get lastSeen => dateTime().nullable()();
  BoolColumn get selected => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

class SampleRecords extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get serverId =>
      text().references(ServerRecords, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get timestamp => dateTime()();
  RealColumn get cpuPercent => real()();
  RealColumn get memPercent => real()();
  RealColumn get swapPercent => real().withDefault(const Constant(0))();
  RealColumn get diskPercent => real()();
  RealColumn get netRxPerSec => real()();
  RealColumn get netTxPerSec => real()();
  RealColumn get gpuPercent => real().nullable()();
  RealColumn get gpuTempC => real().nullable()();
  TextColumn get status => text()();
}

class SettingsRecords extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

class SnapshotCacheRecords extends Table {
  TextColumn get serverId =>
      text().references(ServerRecords, #id, onDelete: KeyAction.cascade)();
  TextColumn get json => text()();
  DateTimeColumn get savedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {serverId};
}

class AlertRecords extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get serverId =>
      text().references(ServerRecords, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get timestamp => dateTime()();
  TextColumn get level => text()();
  TextColumn get metric => text()();
  TextColumn get message => text()();
  DateTimeColumn get resolvedAt => dateTime().nullable()();
}

@DriftDatabase(
  tables: [
    ServerRecords,
    SampleRecords,
    SettingsRecords,
    SnapshotCacheRecords,
    AlertRecords,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'beholder'));

  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async {
      await migrator.createAll();
    },
    onUpgrade: (migrator, from, to) async {
      if (from < 2) {
        await migrator.addColumn(serverRecords, serverRecords.publicHost);
        await migrator.addColumn(serverRecords, serverRecords.mdnsName);
      }
      if (from < 3) {
        await migrator.addColumn(serverRecords, serverRecords.customName);
        await migrator.addColumn(sampleRecords, sampleRecords.swapPercent);
        await migrator.createTable(settingsRecords);
      }
      if (from < 4) {
        await migrator.createTable(snapshotCacheRecords);
      }
      if (from < 5) {
        await migrator.createTable(alertRecords);
      }
    },
  );
}
