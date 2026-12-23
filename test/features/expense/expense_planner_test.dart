import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendflow/core/database/app_database.dart';
import 'package:spendflow/features/calendar/data/calendar_repository.dart';
import 'package:spendflow/features/expense/domain/expense_planner.dart';
import 'package:spendflow/shared/domain/value_objects/money.dart';
import 'package:spendflow/shared/domain/value_objects/year_month.dart';

void main() {
  final month = YearMonth(year: 2027, month: 2);

  test('uses calendar day overrides to choose the amount and payer', () async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(database.close);
    final calendarRepository = CalendarRepository(database);
    final planId = await database
        .into(database.monthlyPlans)
        .insert(
          MonthlyPlansCompanion.insert(year: month.year, month: month.month),
        );
    final types = (await calendarRepository.load(month)).dayTypes;
    final office = types.singleWhere((type) => type.code == 'OFFICE');
    final wfh = types.singleWhere((type) => type.code == 'WFH');
    await calendarRepository.setDates(
      planId: planId,
      month: month,
      days: {2},
      typeId: wfh.id,
    );
    final calendar = await calendarRepository.load(month);

    final expenses = ExpensePlanner.project(
      month: month,
      dayTypeFor: (date) => calendar.typeFor(date)?.id,
      versions: [
        ExpensePlanVersion(
          effectiveFrom: month.firstDay,
          rule: ExpenseRule(
            kind: ExpenseKind.budget,
            startsOn: month.firstDay,
            endsOn: DateTime(2027, 2, 7),
            weekdays: {DateTime.monday, DateTime.tuesday, DateTime.saturday},
            termsByDayType: {
              office.id: (
                amount: Money.fromBaht(100),
                payer: ExpensePayer.self,
              ),
              wfh.id: (amount: Money.fromBaht(50), payer: ExpensePayer.family),
            },
          ),
        ),
      ],
    );

    expect(expenses.map((item) => item.date.day), [1, 2]);
    expect(expenses.map((item) => item.terms.amount), [
      Money.fromBaht(100),
      Money.fromBaht(50),
    ]);
    expect(expenses.map((item) => item.terms.payer), [
      ExpensePayer.self,
      ExpensePayer.family,
    ]);
  });

  test(
    'applies a change from its effective date and keeps earlier occurrences',
    () {
      ExpenseRule rule(int amount) => ExpenseRule(
        kind: ExpenseKind.fixed,
        startsOn: month.firstDay,
        defaultTerms: (
          amount: Money.fromBaht(amount),
          payer: ExpensePayer.self,
        ),
      );

      final expenses = ExpensePlanner.project(
        month: month,
        dayTypeFor: (_) => null,
        versions: [
          ExpensePlanVersion(
            effectiveFrom: DateTime(2027, 2, 3, 14),
            rule: rule(200),
          ),
          ExpensePlanVersion(effectiveFrom: DateTime(2027, 2, 5), rule: null),
          ExpensePlanVersion(
            effectiveFrom: DateTime(2027, 1, 31),
            rule: rule(100),
          ),
        ],
      );

      expect(expenses.map((item) => item.date.day), [1, 2, 3, 4]);
      expect(expenses.map((item) => item.terms.amount.satang), [
        10000,
        10000,
        20000,
        20000,
      ]);
    },
  );

  test('projects a one-time expense once within the requested month', () {
    final day = DateTime(2027, 2, 10);
    final version = ExpensePlanVersion(
      effectiveFrom: month.firstDay,
      rule: ExpenseRule(
        kind: ExpenseKind.oneTime,
        startsOn: day,
        endsOn: day,
        defaultTerms: (amount: Money.fromBaht(950), payer: ExpensePayer.family),
      ),
    );
    final projected = ExpensePlanner.project(
      month: month,
      versions: [version],
      dayTypeFor: (_) => null,
    );
    expect(projected.single.date, day);
    expect(projected.single.kind, ExpenseKind.oneTime);
    expect(
      ExpensePlanner.project(
        month: month.nextMonth,
        versions: [version],
        dayTypeFor: (_) => null,
      ),
      isEmpty,
    );
  });
}
