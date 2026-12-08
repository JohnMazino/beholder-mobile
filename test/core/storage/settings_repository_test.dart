import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:beholder_mobile/core/storage/app_database.dart';
import 'package:beholder_mobile/core/storage/settings_repository.dart';

void main() {
  late AppDatabase database;
  late SettingsRepository repository;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
    repository = SettingsRepository(database);
  });

  tearDown(() => database.close());

  test('reads, writes and overwrites values', () async {
    expect(await repository.read('theme_mode'), isNull);

    await repository.write('theme_mode', 'dark');
    expect(await repository.read('theme_mode'), 'dark');

    await repository.write('theme_mode', 'light');
    expect(await repository.read('theme_mode'), 'light');
  });
}
