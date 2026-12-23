import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendflow/core/database/app_database.dart';
import 'package:spendflow/features/calendar/data/calendar_repository.dart';
import 'package:spendflow/features/expense/data/expense_plan_repository.dart';
import 'package:spendflow/features/expense/domain/expense_planner.dart';
import 'package:spendflow/shared/domain/value_objects/money.dart';
import 'package:spendflow/shared/domain/value_objects/year_month.dart';

void main() {
  test(
    'closing an expense preserves earlier dates and cancels future revisions',
    () async {
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(database.close);
      final repository = ExpensePlanRepository(
        database,
        CalendarRepository(database),
      );
      final month = YearMonth(year: 2027, month: 2);
      final monthlyId = await database
          .into(database.monthlyPlans)
          .insert(
            MonthlyPlansCompanion.insert(year: month.year, month: month.month),
          );
      final dayType = (await repository.load(month)).dayTypes
          .singleWhere((row) => row.code == 'OFFICE');

      Future<void> save(int day, {int? id, ExpenseRule? rule}) =>
          repository.save(
            monthlyPlanId: monthlyId,
            name: 'รถโดยสาร',
            category: 'เดินทาง',
            version: ExpensePlanVersion(
              effectiveFrom: DateTime(2027, 2, day),
              rule: rule,
            ),
            id: id,
          );
      ExpenseRule rule(int baht) => ExpenseRule(
        kind: ExpenseKind.budget,
        startsOn: month.firstDay,
        termsByDayType: {
          dayType.id: (
            amount: Money.fromBaht(baht),
            payer: ExpensePayer.family,
          ),
        },
      );

      await save(1, rule: rule(75));
      final id = (await repository.load(month)).entries.single.plan.id;
      await save(12, id: id, rule: rule(100));
      await save(3, id: id);
      final entry = (await repository.load(month)).entries.single;
      expect(entry.versions, hasLength(2));
      expect(entry.occurrences.map((expense) => expense.date.day), [1, 2]);
      expect(entry.occurrences.first.terms.payer, ExpensePayer.family);
      expect(entry.occurrences.first.terms.amount, Money.fromBaht(75));
    },
  );
}
