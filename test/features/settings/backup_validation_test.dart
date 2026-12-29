import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:spendflow/core/database/app_database.dart';
import 'package:spendflow/core/errors/app_exception.dart';
import 'package:spendflow/features/settings/data/backup_repository.dart';

void main() {
  late Directory directory;
  late AppDatabase database;
  late BackupRepository backup;
  late File snapshot;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('spendflow_guard_');
    addTearDown(() => directory.delete(recursive: true));
    database = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(database.close);
    backup = BackupRepository(database);
    snapshot = File('${directory.path}/backup.sqlite');
    await backup.exportTo(snapshot);
    await database.appSettingsDao.setValue('marker', 'keep');
  });

  void edit(String sql) {
    final db = sqlite3.open(snapshot.path);
    try {
      db.execute(sql);
    } finally {
      db.close();
    }
  }

  test('preview and restore a v1 copy without upgrading the source', () async {
    edit('''
      DROP TABLE family_payments;
      DROP TABLE family_mode_changes;
      DROP TABLE expense_records;
      DROP TABLE expense_plan_rules;
      DROP TABLE expense_plan_versions;
      DROP TABLE expense_plans;
      DROP TABLE expense_categories;
      DROP TABLE income_receipts;
      DROP TABLE income_plan_day_types;
      DROP TABLE income_plans;
      DROP TABLE calendar_days;
      DROP TABLE calendar_weekdays;
      ALTER TABLE monthly_plans DROP COLUMN notes;
      ALTER TABLE monthly_plans DROP COLUMN family_payer_name;
      ALTER TABLE monthly_plans DROP COLUMN family_mode;
      INSERT INTO monthly_plans (year, month) VALUES (2027, 2);
      PRAGMA user_version = 1;
    ''');
    final bytes = await snapshot.readAsBytes();
    expect(await backup.inspect(snapshot), 1);
    await backup.restoreFrom(snapshot);
    final plan = await database.select(database.monthlyPlans).getSingle();
    expect((plan.year, plan.month, plan.familyMode), (2027, 2, 'offset'));
    expect(await snapshot.readAsBytes(), bytes);
    expect(await directory.list().toList(), hasLength(1));
  });

  group('backup validation', () {
    setUp(() {
      edit('''
        INSERT INTO monthly_plans(id, year, month) VALUES (1, 2024, 2);
        INSERT INTO expense_categories(id, name) VALUES (1, 'อาหาร');
        INSERT INTO expense_plans(id, monthly_plan_id, category_id, name)
          VALUES (1, 1, 1, 'ข้าว');
        INSERT INTO expense_plan_versions(
          id, expense_plan_id, effective_from, is_active, kind, starts_on, weekdays_mask
        ) VALUES (1, 1, '2024-02-01', 1, 'budget', '2024-02-01', 254);
        INSERT INTO expense_plan_rules(version_id, day_type_id, amount_satang, payer)
          VALUES (1, 1, 7500, 'self');
        INSERT INTO expense_records(
          monthly_plan_id, expense_plan_id, date, name, category, actual_satang, payer
        ) VALUES (1, 1, '2024-02-29', 'ข้าว', 'อาหาร', 0, 'self');
        INSERT INTO income_plans(id, monthly_plan_id, title, kind, amount_satang, due_date)
          VALUES (1, 1, 'งาน', 'fixed', 50000, '2024-02-28');
        INSERT INTO income_receipts(income_plan_id, amount_satang, received_date)
          VALUES (1, 50000, '2024-03-02');
        INSERT INTO family_payments(monthly_plan_id, date, amount_satang)
          VALUES (1, '2024-03-05', 500);
      ''');
    });

    test(
      'supports day-type rules, zero expenses and cross-month payments',
      () async {
        expect(await backup.inspect(snapshot), database.schemaVersion);
        await backup.restoreFrom(snapshot);
        expect(
          (await database.select(database.expenseRecords).getSingle())
              .actualSatang,
          0,
        );
        expect(
          (await database.select(database.incomeReceipts).getSingle())
              .receivedDate,
          '2024-03-02',
        );
        expect(
          (await database.select(database.familyPayments).getSingle()).date,
          '2024-03-05',
        );
      },
    );

    for (final (reason, sql) in [
      ('unsupported version', 'PRAGMA user_version = 999'),
      ('extra table', 'CREATE TABLE unrelated(id INTEGER)'),
      ('view', 'CREATE VIEW unrelated AS SELECT 1'),
      (
        'trigger',
        'CREATE TRIGGER sqliteX AFTER DELETE ON day_types BEGIN SELECT 1; END',
      ),
      (
        'hidden field',
        'ALTER TABLE monthly_plans ADD COLUMN extra AS (year + 1)',
      ),
      ('damaged schema', 'ALTER TABLE expense_records DROP COLUMN notes'),
      (
        'missing reference',
        'PRAGMA foreign_keys = OFF; DELETE FROM day_types WHERE id = 1',
      ),
      (
        'unsupported family mode',
        "UPDATE monthly_plans SET family_mode = 'other'",
      ),
      ('unsupported payer', "UPDATE expense_records SET payer = 'SELF'"),
      ('invalid day', "UPDATE expense_records SET date = '2024-02-30'"),
      ('wrong month', "UPDATE expense_records SET date = '2024-03-01'"),
      (
        'invalid amount type',
        "UPDATE expense_records SET actual_satang = 'bad'",
      ),
      ('negative expense', 'UPDATE expense_records SET actual_satang = -1'),
      (
        'missing calendar default',
        "DELETE FROM day_types WHERE code = 'WEEKEND'",
      ),
      (
        'daily income without eligible days',
        "UPDATE income_plans SET kind = 'daily', all_workdays = 0",
      ),
      ('missing due date', 'UPDATE income_plans SET due_date = NULL'),
      (
        'plan without versions',
        'DELETE FROM expense_plan_rules; DELETE FROM expense_plan_versions',
      ),
      ('missing terms', 'DELETE FROM expense_plan_rules'),
      ('empty weekdays', 'UPDATE expense_plan_versions SET weekdays_mask = 0'),
      (
        'invalid date range',
        "UPDATE expense_plan_versions SET ends_on = '2024-01-20'",
      ),
    ]) {
      test('rejects $reason before replacing live data', () async {
        edit(sql);
        await expectLater(
          backup.inspect(snapshot),
          throwsA(isA<AppException>()),
        );
        await expectLater(
          backup.restoreFrom(snapshot),
          throwsA(isA<AppException>()),
        );
        expect(await database.appSettingsDao.getValue('marker'), 'keep');
        expect(await database.select(database.monthlyPlans).get(), isEmpty);
        expect(await directory.list().toList(), hasLength(1));
      });
    }
  });
}
