import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

class ServerRecords extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get host => text()();
  IntColumn get port => integer()();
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
  RealColumn get diskPercent => real()();
  RealColumn get netRxPerSec => real()();
  RealColumn get netTxPerSec => real()();
  RealColumn get gpuPercent => real().nullable()();
  RealColumn get gpuTempC => real().nullable()();
  TextColumn get status => text()();
}

@DriftDatabase(tables: [ServerRecords, SampleRecords])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'beholder'));

  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 1;
}
