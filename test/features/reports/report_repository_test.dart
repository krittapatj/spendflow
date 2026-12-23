import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendflow/core/database/app_database.dart';
import 'package:spendflow/features/calendar/data/calendar_repository.dart';
import 'package:spendflow/features/expense/data/expense_plan_repository.dart';
import 'package:spendflow/features/expense/data/expense_tracking_repository.dart';
import 'package:spendflow/features/expense/domain/expense_planner.dart';
import 'package:spendflow/features/income/data/income_repository.dart';
import 'package:spendflow/features/reports/data/report_repository.dart';
import 'package:spendflow/shared/domain/value_objects/money.dart';
import 'package:spendflow/shared/domain/value_objects/year_month.dart';

import '../../helpers/fake_app_clock.dart';

void main() {
  test('reports expenses by date and income by full month without writing automatic expenses', () async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(database.close);
    final calendar = CalendarRepository(database);
    final clock = FakeAppClock(DateTime(2027, 3, 15));
    final plans = ExpensePlanRepository(database, calendar);
    final tracking = ExpenseTrackingRepository(database, plans, clock);
    final income = IncomeRepository(database, calendar, clock);
    for (final index in [2, 3]) {
      final month = YearMonth(year: 2027, month: index);
      final id = await database
          .into(database.monthlyPlans)
          .insert(
            MonthlyPlansCompanion.insert(year: month.year, month: month.month),
          );
      await database
          .into(database.incomePlans)
          .insert(
            IncomePlansCompanion.insert(
              monthlyPlanId: id,
              title: 'เงินเดือน',
              kind: 'fixed',
              amountSatang: 100000,
              dueDate: Value(index == 2 ? '2027-02-28' : '2027-03-31'),
            ),
          );
      await plans.save(
        monthlyPlanId: id,
        name: 'รถโดยสาร',
        category: 'เดินทาง',
        version: ExpensePlanVersion(
          effectiveFrom: month.firstDay,
          rule: ExpenseRule(
            kind: ExpenseKind.fixed,
            startsOn: month.firstDay,
            defaultTerms: (
              amount: Money.fromBaht(10),
              payer: ExpensePayer.self,
            ),
          ),
        ),
      );
    }
    final report = await ReportRepository(
      database,
      tracking,
      income,
    ).load((start: DateTime(2027, 2, 27), end: DateTime(2027, 3, 2)));
    expect(report.lines, hasLength(4));
    expect(report.expenses.planned, Money.fromBaht(40));
    expect(report.expenses.reserved, Money.fromBaht(40));
    expect(report.incomeByMonth.values.map((total) => total.forecast), [
      Money.fromBaht(1000),
      Money.fromBaht(1000),
    ]);
    expect(await database.select(database.expenseRecords).get(), isEmpty);
  });
}
