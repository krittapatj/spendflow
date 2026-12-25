import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendflow/core/database/app_database.dart';
import 'package:spendflow/core/errors/app_exception.dart';
import 'package:spendflow/features/budget/domain/budget_calculator.dart';
import 'package:spendflow/features/calendar/data/calendar_repository.dart';
import 'package:spendflow/features/expense/data/expense_plan_repository.dart';
import 'package:spendflow/features/expense/data/expense_tracking_repository.dart';
import 'package:spendflow/features/expense/domain/expense_planner.dart';
import 'package:spendflow/features/income/data/income_repository.dart';
import 'package:spendflow/features/income/domain/income_calculator.dart';
import 'package:spendflow/features/reports/data/report_repository.dart';
import 'package:spendflow/features/settings/data/backup_repository.dart';
import 'package:spendflow/shared/domain/value_objects/money.dart';
import 'package:spendflow/shared/domain/value_objects/year_month.dart';

import 'helpers/fake_app_clock.dart';

void main() {
  test(
    'SQLITE_FULL preserves committed data across reopen and retry',
    () async {
      final dir = await Directory.systemTemp.createTemp('sf_full_');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/full.sqlite');
      final db = AppDatabase.forTesting(NativeDatabase(file));
      try {
        await db.appSettingsDao.setValue('marker', 'original');
        final pages = (await db.customSelect('PRAGMA page_count').getSingle())
            .read<int>('page_count');
        await db.customStatement('PRAGMA max_page_count = $pages');
        await expectLater(
          db.appSettingsDao.setValue('marker', 'x' * 1048576),
          throwsA(
            isA<SqliteException>().having(
              (e) => e.resultCode,
              'SQLITE_FULL',
              13,
            ),
          ),
        );
      } finally {
        await db.close();
      }
      final reopened = AppDatabase.forTesting(NativeDatabase(file));
      addTearDown(reopened.close);
      expect(await reopened.appSettingsDao.getValue('marker'), 'original');
      expect(
        (await reopened.customSelect('PRAGMA integrity_check').getSingle())
            .data
            .values
            .single,
        'ok',
      );
      await reopened.appSettingsDao.setValue('marker', 'retry');
      expect(await reopened.appSettingsDao.getValue('marker'), 'retry');
    },
  );

  test('Leap February separates actual spending from reserved money', () {
    final budget = ExpenseBudget.calculate([
      for (var day = 1; day <= 29; day++)
        (
          planned: Money.fromBaht(100),
          actual: switch (day) {
            8 => Money.fromSatang(7525),
            9 => const Money.zero(),
            10 => Money.fromBaht(120),
            _ => null,
          },
          payer: ExpensePayer.self,
        ),
      (planned: null, actual: Money.fromBaht(30), payer: ExpensePayer.self),
    ]);
    expect(budget.recorded.satang, 22525);
    expect(budget.reserved.satang, 260000);
    expect(budget.saved.satang, 12475);
    expect(budget.overspent.satang, 2000);
    expect(budget.freeSpending(Money.fromBaht(10000)).satang, 717475);
  });
  test('21 eligible days, 10 elapsed and support still pending', () {
    final result = IncomeCalculator.calculate(
      month: YearMonth(year: 2028, month: 2),
      asOf: DateTime(2028, 2, 11),
      dayTypeFor: (d) => (id: d.day <= 17 ? 1 : 2, isWorkDay: d.day <= 21),
      dailyRates: [DailyIncomeRate(Money.fromBaht(250))],
      scheduled: [
        (amount: Money.fromBaht(4000), dueDate: DateTime(2028, 2, 29)),
      ],
    );
    expect(result.forecast.satang, 925000);
    expect(result.accrued.satang, 250000);
    expect(result.received.satang, 0);
  });
  test('free spending equals income less actuals and pending reservations to the satang', () {
    for (final planned in [null, 1, 1025, 9999999999]) {
      for (final actual in [null, 0, 1, 2050, 9999999999]) {
        for (final payer in ExpensePayer.values) {
          final budget = ExpenseBudget.calculate([
            (
              planned: planned == null ? null : Money.fromSatang(planned),
              actual: actual == null ? null : Money.fromSatang(actual),
              payer: payer,
            ),
          ]);
          expect(
            budget.freeSpending(const Money.zero()).satang,
            -(actual ?? planned ?? 0),
          );
          expect(budget.reserved.satang, actual == null ? planned ?? 0 : 0);
        }
      }
    }
  });
  test(
    'cross-year backfill is idempotent and future days stay planned',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final calendar = CalendarRepository(db);
      final clock = FakeAppClock(DateTime(2028, 1, 2));
      final plans = ExpensePlanRepository(db, calendar);
      final tracking = ExpenseTrackingRepository(db, plans, clock);
      for (final start in [DateTime(2027, 12, 31), DateTime(2028, 1, 1)]) {
        final id = await db
            .into(db.monthlyPlans)
            .insert(
              MonthlyPlansCompanion.insert(
                year: start.year,
                month: start.month,
              ),
            );
        await plans.save(
          monthlyPlanId: id,
          name: 'รถ',
          category: 'เดินทาง',
          version: ExpensePlanVersion(
            effectiveFrom: start,
            rule: ExpenseRule(
              kind: ExpenseKind.fixed,
              startsOn: start,
              defaultTerms: (
                amount: Money.fromSatang(1025),
                payer: ExpensePayer.self,
              ),
            ),
          ),
        );
      }
      await Future.wait([tracking.synchronize(), tracking.synchronize()]);
      expect(await db.select(db.expenseRecords).get(), hasLength(3));
      await expectLater(
        tracking.save(
          date: DateTime(2028, 1, 3),
          amount: Money.fromBaht(1),
          name: 'a',
          category: 'b',
          payer: ExpensePayer.self,
          notes: '',
        ),
        throwsA(isA<AppException>()),
      );
      final report = await ReportRepository(
        db,
        tracking,
        IncomeRepository(db, calendar, clock),
      ).load((start: DateTime(2027, 12, 31), end: DateTime(2028, 1, 3)));
      expect(report.expenses.recorded.satang, 3075);
      expect(report.expenses.reserved.satang, 1025);
      expect(report.incomeByMonth, hasLength(2));
    },
  );
  test('restore rolls back after a failed insert and allows a retry', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final dir = await Directory.systemTemp.createTemp('sf_rollback');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/copy.db');
    final backup = BackupRepository(db);
    await db
        .into(db.monthlyPlans)
        .insert(MonthlyPlansCompanion.insert(year: 2028, month: 2));
    await backup.exportTo(file);
    await expectLater(backup.exportTo(file), throwsA(isA<AppException>()));
    await db.appSettingsDao.setValue('marker', 'keep');
    await db.customStatement(
      "CREATE TEMP TRIGGER fail_insert BEFORE INSERT ON main.monthly_plans BEGIN SELECT RAISE(ABORT, 'test failure'); END",
    );
    await expectLater(
      backup.restoreFrom(file),
      throwsA(predicate((e) => e.toString().contains('test failure'))),
    );
    expect(await db.appSettingsDao.getValue('marker'), 'keep');
    expect(await db.select(db.monthlyPlans).get(), hasLength(1));
    await db.customStatement('DROP TRIGGER fail_insert');
    await backup.restoreFrom(file);
    expect(await db.appSettingsDao.getValue('marker'), isNull);
  });
}
