import 'package:drift/drift.dart';

import 'package:spendflow/core/database/app_database.dart';
import 'package:spendflow/core/database/tables/app_settings_table.dart';

part 'app_settings_dao.g.dart';

@DriftAccessor(tables: [AppSettings])
class AppSettingsDao extends DatabaseAccessor<AppDatabase>
    with _$AppSettingsDaoMixin {
  AppSettingsDao(super.attachedDatabase);

  Future<List<AppSettingRow>> getAll() {
    return (select(
      appSettings,
    )..orderBy([(table) => OrderingTerm.asc(table.key)])).get();
  }

  Stream<List<AppSettingRow>> watchAll() {
    return (select(
      appSettings,
    )..orderBy([(table) => OrderingTerm.asc(table.key)])).watch();
  }

  Future<AppSettingRow?> getByKey(String key) {
    return (select(
      appSettings,
    )..where((table) => table.key.equals(key))).getSingleOrNull();
  }

  Future<String?> getValue(String key) async {
    final setting = await getByKey(key);

    return setting?.value;
  }

  Stream<String?> watchValue(String key) {
    return (select(appSettings)..where((table) => table.key.equals(key)))
        .watchSingleOrNull()
        .map((setting) => setting?.value);
  }

  Future<void> setValue(String key, String value) async {
    final normalizedKey = key.trim();

    if (normalizedKey.isEmpty || normalizedKey.length > 100) {
      throw ArgumentError.value(
        key,
        'key',
        'Setting key must contain 1-100 characters.',
      );
    }

    await into(appSettings).insertOnConflictUpdate(
      AppSettingsCompanion.insert(
        key: normalizedKey,
        value: value,
        updatedAt: Value(DateTime.now().toUtc()),
      ),
    );
  }

  Future<int> deleteByKey(String key) {
    return (delete(appSettings)..where((table) => table.key.equals(key))).go();
  }
}
