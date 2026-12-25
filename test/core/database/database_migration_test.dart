import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendflow/core/database/app_database.dart';

void main() {
  for (final version in [4, 5, 6]) {
    test(
      'upgrades v$version and defaults existing income to ordinary income',
      () async {
        final directory = await Directory.systemTemp.createTemp(
          'spendflow_v${version}_',
        );
        addTearDown(() => directory.delete(recursive: true));
        final file = File(
          '${directory.path}${Platform.pathSeparator}v$version.sqlite',
        );
        final previous = AppDatabase.forTesting(NativeDatabase(file));
        try {
          final planId = await previous
              .into(previous.monthlyPlans)
              .insert(MonthlyPlansCompanion.insert(year: 2027, month: 2));
          await previous
              .into(previous.incomePlans)
              .insert(
                IncomePlansCompanion.insert(
                  monthlyPlanId: planId,
                  title: 'เงินเดือน',
                  kind: 'fixed',
                  amountSatang: 100000,
                ),
              );
          await previous.customStatement('DROP TABLE family_payments');
          await previous.customStatement('DROP TABLE family_mode_changes');
          await previous.customStatement(
            'ALTER TABLE income_plans DROP COLUMN is_family_support',
          );
          if (version < 6) {
            await previous.customStatement('DROP TABLE expense_records');
          }
          if (version == 4) {
            for (final table in [
              'expense_plan_rules',
              'expense_plan_versions',
              'expense_plans',
              'expense_categories',
            ]) {
              await previous.customStatement('DROP TABLE $table');
            }
          } else {
            await previous
                .into(previous.expenseCategories)
                .insert(ExpenseCategoriesCompanion.insert(name: 'เดินทาง'));
          }
          await previous.customStatement('PRAGMA user_version = $version');
        } finally {
          await previous.close();
        }
        final database = AppDatabase.forTesting(NativeDatabase(file));
        addTearDown(database.close);
        expect(await database.getDatabaseVersion(), 7);
        final row = await database.select(database.incomePlans).getSingle();
        expect(row.amountSatang, 100000);
        expect(row.isFamilySupport, isFalse);
        expect(await database.select(database.expenseRecords).get(), isEmpty);
        expect(
          (await database.select(database.expenseCategories).get()).map(
            (e) => e.name,
          ),
          version == 4 ? <String>[] : ['เดินทาง'],
        );
        expect(
          await database.customSelect('PRAGMA foreign_key_check').get(),
          isEmpty,
        );
      },
    );
  }
  test('Upgrades v3 and preserves calendar settings and plans', () async {
    final directory = await Directory.systemTemp.createTemp('spendflow_v3_');
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}${Platform.pathSeparator}v3.sqlite');
    final previous = AppDatabase.forTesting(NativeDatabase(file));
    try {
      final planId = await previous
          .into(previous.monthlyPlans)
          .insert(MonthlyPlansCompanion.insert(year: 2027, month: 2));
      await previous
          .into(previous.calendarDays)
          .insert(
            CalendarDaysCompanion.insert(
              monthlyPlanId: planId,
              date: '2027-02-01',
              dayTypeId: 1,
            ),
          );
      await previous.customStatement('DROP TABLE family_payments');
      await previous.customStatement('DROP TABLE family_mode_changes');
      await previous.customStatement('DROP TABLE expense_records');
      await previous.customStatement('DROP TABLE expense_plan_rules');
      await previous.customStatement('DROP TABLE expense_plan_versions');
      await previous.customStatement('DROP TABLE expense_plans');
      await previous.customStatement('DROP TABLE expense_categories');
      await previous.customStatement('DROP TABLE income_receipts');
      await previous.customStatement('DROP TABLE income_plan_day_types');
      await previous.customStatement('DROP TABLE income_plans');
      await previous.customStatement('PRAGMA user_version = 3');
    } finally {
      await previous.close();
    }

    final migrated = AppDatabase.forTesting(NativeDatabase(file));
    addTearDown(migrated.close);
    expect(await migrated.getDatabaseVersion(), 7);
    expect(
      (await migrated.select(migrated.calendarDays).getSingle()).date,
      '2027-02-01',
    );
    expect(await migrated.select(migrated.incomePlans).get(), isEmpty);
    expect(await migrated.select(migrated.incomeReceipts).get(), isEmpty);
  });

  test('Upgrades a v2 database without changing its monthly plan', () async {
    final directory = await Directory.systemTemp.createTemp('spendflow_v2_');
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}${Platform.pathSeparator}v2.sqlite');
    final previous = AppDatabase.forTesting(NativeDatabase(file));
    try {
      await previous
          .into(previous.monthlyPlans)
          .insert(MonthlyPlansCompanion.insert(year: 2027, month: 2));
      await previous.customStatement('DROP TABLE family_payments');
      await previous.customStatement('DROP TABLE family_mode_changes');
      await previous.customStatement('DROP TABLE expense_records');
      await previous.customStatement('DROP TABLE expense_plan_rules');
      await previous.customStatement('DROP TABLE expense_plan_versions');
      await previous.customStatement('DROP TABLE expense_plans');
      await previous.customStatement('DROP TABLE expense_categories');
      await previous.customStatement('DROP TABLE income_receipts');
      await previous.customStatement('DROP TABLE income_plan_day_types');
      await previous.customStatement('DROP TABLE income_plans');
      await previous.customStatement('DROP TABLE calendar_days');
      await previous.customStatement('DROP TABLE calendar_weekdays');
      await previous.customStatement('PRAGMA user_version = 2');
    } finally {
      await previous.close();
    }

    final migrated = AppDatabase.forTesting(NativeDatabase(file));
    addTearDown(migrated.close);
    expect(await migrated.getDatabaseVersion(), 7);
    final plan = await migrated.select(migrated.monthlyPlans).getSingle();
    expect((plan.year, plan.month, plan.familyMode), (2027, 2, 'offset'));
    expect(await migrated.select(migrated.calendarDays).get(), isEmpty);
    expect(await migrated.select(migrated.calendarWeekdays).get(), isEmpty);
  });

  test('Upgrades a v1 database and preserves its existing records', () async {
    final directory = await Directory.systemTemp.createTemp('spendflow_v1_');
    final file = File(
      '${directory.path}${Platform.pathSeparator}spendflow.sqlite',
    );
    addTearDown(() => directory.delete(recursive: true));

    // Freeze the v1 schema so this fixture does not depend on current tables.
    final database = AppDatabase.forTesting(
      NativeDatabase(
        file,
        setup: (sqlite) {
          sqlite.execute('''
            CREATE TABLE app_settings (
              key TEXT NOT NULL PRIMARY KEY,
              value TEXT NOT NULL,
              updated_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER))
            );
            CREATE TABLE monthly_plans (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              year INTEGER NOT NULL CHECK (year BETWEEN 1 AND 9999),
              month INTEGER NOT NULL CHECK (month BETWEEN 1 AND 12),
              created_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER)),
              updated_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER)),
              UNIQUE(year, month)
            );
            CREATE TABLE day_types (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              code TEXT NOT NULL UNIQUE,
              name TEXT NOT NULL,
              is_work_day INTEGER NOT NULL DEFAULT 0 CHECK (is_work_day IN (0, 1)),
              is_system INTEGER NOT NULL DEFAULT 0 CHECK (is_system IN (0, 1)),
              is_active INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0, 1)),
              sort_order INTEGER NOT NULL DEFAULT 0
            );
            INSERT INTO app_settings (key, value) VALUES ('language', 'en');
            INSERT INTO day_types (id, code, name) VALUES (9, 'CUSTOM', 'วันพิเศษ');
            INSERT INTO monthly_plans (id, year, month, created_at, updated_at)
            VALUES (7, 2026, 12, 1796083200, 1796169600);
            PRAGMA user_version = 1;
          ''');
        },
      ),
    );

    try {
      expect(await database.getDatabaseVersion(), 7);
      expect(await database.isForeignKeysEnabled(), isTrue);

      final plan = await database.select(database.monthlyPlans).getSingle();
      expect(plan.id, 7);
      expect(plan.year, 2026);
      expect(plan.month, 12);
      expect(plan.createdAt.millisecondsSinceEpoch, 1796083200000);
      expect(plan.updatedAt.millisecondsSinceEpoch, 1796169600000);
      expect(plan.familyMode, 'offset');
      expect(plan.familyPayerName, 'แม่');
      expect(plan.notes, isNull);

      expect(await database.appSettingsDao.getValue('language'), 'en');
      expect(
        (await database.select(database.dayTypes).getSingle()).name,
        'วันพิเศษ',
      );
    } finally {
      await database.close();
    }

    final reopened = AppDatabase.forTesting(NativeDatabase(file));
    addTearDown(reopened.close);
    expect(await reopened.getDatabaseVersion(), 7);
    expect((await reopened.select(reopened.monthlyPlans).getSingle()).id, 7);
  });
}
