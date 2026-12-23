import 'package:drift/drift.dart';

import 'package:spendflow/core/constants/database_constants.dart';
import 'package:spendflow/core/database/database_connection.dart';
import 'package:spendflow/core/database/migrations/database_migrations.dart';

import 'package:spendflow/core/database/tables/app_settings_table.dart';
import 'package:spendflow/core/database/tables/calendar_days_table.dart';
import 'package:spendflow/core/database/tables/calendar_weekdays_table.dart';
import 'package:spendflow/core/database/tables/monthly_plans_table.dart';
import 'package:spendflow/core/database/tables/day_types_table.dart';
import 'package:spendflow/core/database/tables/income_plan_day_types_table.dart';
import 'package:spendflow/core/database/tables/income_plans_table.dart';
import 'package:spendflow/core/database/tables/income_receipts_table.dart';
import 'package:spendflow/core/database/tables/expense_categories_table.dart';
import 'package:spendflow/core/database/tables/expense_plans_table.dart';
import 'package:spendflow/core/database/tables/expense_plan_versions_table.dart';
import 'package:spendflow/core/database/tables/expense_plan_rules_table.dart';
import 'package:spendflow/core/database/tables/expense_records_table.dart';
import 'package:spendflow/core/database/tables/family_mode_changes_table.dart';
import 'package:spendflow/core/database/tables/family_payments_table.dart';

import 'package:spendflow/core/database/daos/app_settings_dao.dart';
import 'package:spendflow/core/database/daos/monthly_plan_dao.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    AppSettings,
    MonthlyPlans,
    DayTypes,
    CalendarDays,
    CalendarWeekdays,
    IncomePlans,
    IncomePlanDayTypes,
    IncomeReceipts,
    ExpenseCategories,
    ExpensePlans,
    ExpensePlanVersions,
    ExpensePlanRules,
    ExpenseRecords,
    FamilyModeChanges,
    FamilyPayments,
  ],
  daos: [AppSettingsDao, MonthlyPlanDao],
)
class AppDatabase extends _$AppDatabase {
  // Production database.
  AppDatabase() : super(AppDatabaseConnection.open());

  // Custom executor for tests.
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => DatabaseConstants.schemaVersion;

  @override
  MigrationStrategy get migration => DatabaseMigrations.create(this);

  Future<bool> isHealthy() async {
    final result = await customSelect('SELECT 1 AS healthy').getSingle();

    return result.read<int>('healthy') == 1;
  }

  Future<bool> isForeignKeysEnabled() async {
    final result = await customSelect('PRAGMA foreign_keys').getSingle();

    return result.read<int>('foreign_keys') == 1;
  }

  Future<int> getDatabaseVersion() async {
    final result = await customSelect('PRAGMA user_version').getSingle();

    return result.read<int>('user_version');
  }
}
