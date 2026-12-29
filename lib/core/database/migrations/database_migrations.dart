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
        if (from < 1 || from >= to || to > 7) {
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

          if (from < 4 && to >= 4) {
            await migrator.createTable(database.incomePlans);
            await migrator.createTable(database.incomePlanDayTypes);
            await migrator.createTable(database.incomeReceipts);
          }

          if (from < 5 && to >= 5) {
            await migrator.createTable(database.expenseCategories);
            await migrator.createTable(database.expensePlans);
            await migrator.createTable(database.expensePlanVersions);
            await migrator.createTable(database.expensePlanRules);
          }

          if (from < 6 && to >= 6) {
            await migrator.createTable(database.expenseRecords);
          }

          if (from < 7 && to >= 7) {
            if (from >= 4) {
              await migrator.addColumn(
                database.incomePlans,
                database.incomePlans.isFamilySupport,
              );
            }
            await migrator.createTable(database.familyModeChanges);
            await migrator.createTable(database.familyPayments);
          }

          // Commit the schema version with the columns so opening can be retried.
          await database.customStatement('PRAGMA user_version = $to');
        });
      },

      beforeOpen: (details) async {
        await database.customStatement('PRAGMA trusted_schema = OFF');
        await database.customStatement('PRAGMA secure_delete = ON');
        await database.customStatement('PRAGMA foreign_keys = ON');
        // Also add the index to existing v7 installations on the next open.
        await database.customStatement(
          'CREATE INDEX IF NOT EXISTS expense_records_month_idx '
          'ON expense_records(monthly_plan_id)',
        );
      },
    );
  }
}
