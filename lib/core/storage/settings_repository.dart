import 'app_database.dart';

/// Small key/value store for app preferences.
class SettingsRepository {
  SettingsRepository(this._db);

  final AppDatabase _db;

  Future<String?> read(String key) async {
    final query = _db.select(_db.settingsRecords)
      ..where((table) => table.key.equals(key));
    final row = await query.getSingleOrNull();
    return row?.value;
  }

  Future<void> write(String key, String value) {
    return _db
        .into(_db.settingsRecords)
        .insertOnConflictUpdate(
          SettingsRecordsCompanion.insert(key: key, value: value),
        );
  }

  Stream<String?> watch(String key) {
    final query = _db.select(_db.settingsRecords)
      ..where((table) => table.key.equals(key));
    return query.watchSingleOrNull().map((row) => row?.value);
  }
}
