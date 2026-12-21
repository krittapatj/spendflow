import 'package:drift/drift.dart';

import 'package:spendflow/core/database/app_database.dart';
import 'package:spendflow/core/database/migrations/database_seeder.dart';

abstract final class DatabaseMigrations {
  static MigrationStrategy create(AppDatabase database) {
    return MigrationStrategy(
      onCreate: (migrator) async {
        await migrator.createAll();

        await DatabaseSeeder.seed(database);
      },

      onUpgrade: (migrator, from, to) async {
        if (from < 1 || from >= to || to > 3) {
          throw UnsupportedError(
            'Unsupported database migration: $from -> $to',
          );
        }

        await database.transaction(() async {
          if (from < 2 && to >= 2) {
            final plans = database.monthlyPlans;
            await migrator.addColumn(plans, plans.familyMode);
            await migrator.addColumn(plans, plans.familyPayerName);
            await migrator.addColumn(plans, plans.notes);
          }
          if (from < 3 && to >= 3) {
            await migrator.createTable(database.calendarDays);
            await migrator.createTable(database.calendarWeekdays);
          }

          // Commit the schema version with the columns so opening can be retried.
          await database.customStatement('PRAGMA user_version = $to');
        });
      },

      beforeOpen: (details) async {
        await database.customStatement('PRAGMA foreign_keys = ON');
      },
    );
  }
}
