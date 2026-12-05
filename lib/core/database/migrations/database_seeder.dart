import 'package:drift/drift.dart';

import 'package:spendflow/core/constants/database_constants.dart';
import 'package:spendflow/core/database/app_database.dart';

abstract final class DatabaseSeeder {
  static Future<void> seed(AppDatabase database) async {
    await database.transaction(() async {
      await _seedAppSettings(database);
      await _seedDayTypes(database);
    });
  }

  static Future<void> _seedAppSettings(AppDatabase database) async {
    final settings = <String, String>{
      DatabaseConstants.languageKey: DatabaseConstants.defaultLanguage,
      DatabaseConstants.currencyKey: DatabaseConstants.defaultCurrency,
      DatabaseConstants.themeModeKey: DatabaseConstants.defaultThemeMode,
    };

    for (final entry in settings.entries) {
      await database
          .into(database.appSettings)
          .insert(
            AppSettingsCompanion.insert(key: entry.key, value: entry.value),
            mode: InsertMode.insertOrIgnore,
          );
    }
  }

  static Future<void> _seedDayTypes(AppDatabase database) async {
    final dayTypes = [
      DayTypesCompanion.insert(
        code: DatabaseConstants.officeDayCode,
        name: 'ทำงานที่สำนักงาน',
        isWorkDay: const Value(true),
        isSystem: const Value(true),
        sortOrder: const Value(1),
      ),
      DayTypesCompanion.insert(
        code: DatabaseConstants.wfhDayCode,
        name: 'ทำงานที่บ้าน',
        isWorkDay: const Value(true),
        isSystem: const Value(true),
        sortOrder: const Value(2),
      ),
      DayTypesCompanion.insert(
        code: DatabaseConstants.weekendDayCode,
        name: 'วันหยุดสุดสัปดาห์',
        isSystem: const Value(true),
        sortOrder: const Value(3),
      ),
      DayTypesCompanion.insert(
        code: DatabaseConstants.holidayDayCode,
        name: 'วันหยุด',
        isSystem: const Value(true),
        sortOrder: const Value(4),
      ),
      DayTypesCompanion.insert(
        code: DatabaseConstants.leaveDayCode,
        name: 'วันลา',
        isSystem: const Value(true),
        sortOrder: const Value(5),
      ),
    ];

    for (final dayType in dayTypes) {
      await database
          .into(database.dayTypes)
          .insert(dayType, mode: InsertMode.insertOrIgnore);
    }
  }
}
