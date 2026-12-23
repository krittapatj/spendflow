import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendflow/core/database/app_database.dart';
import 'package:spendflow/core/errors/app_exception.dart';
import 'package:spendflow/features/calendar/data/calendar_repository.dart';
import 'package:spendflow/features/expense/data/expense_plan_repository.dart';
import 'package:spendflow/features/expense/domain/expense_planner.dart';
import 'package:spendflow/features/income/data/income_repository.dart';
import 'package:spendflow/features/monthly_plan/data/repositories/drift_monthly_plan_repository.dart';
import 'package:spendflow/features/monthly_plan/domain/services/monthly_plan_service.dart';
import 'package:spendflow/shared/domain/value_objects/money.dart';
import 'package:spendflow/shared/domain/value_objects/year_month.dart';

import '../../helpers/fake_app_clock.dart';

void main() {
  test(
    'copying a month keeps recurring configuration but never copies actuals',
    () async {
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(database.close);
      final clock = FakeAppClock(DateTime(2027, 1, 31));
      final calendar = CalendarRepository(database);
      final income = IncomeRepository(database, calendar, clock);
      final expenses = ExpensePlanRepository(database, calendar);
      final service = MonthlyPlanService(
        DriftMonthlyPlanRepository(database.monthlyPlanDao, clock),
      );
      final january = YearMonth(year: 2027, month: 1);
      final february = january.nextMonth;

      final source = await database
          .into(database.monthlyPlans)
          .insert(
            MonthlyPlansCompanion.insert(
              year: 2027,
              month: 1,
              notes: const Value('ข้อมูลเก่า'),
            ),
          );
      await calendar.setWeekday(source, DateTime.monday, 2);
      await calendar.setDates(
        planId: source,
        month: january,
        days: {4},
        typeId: 4,
      );
      final recurringId = await database
          .into(database.incomePlans)
          .insert(
            IncomePlansCompanion.insert(
              monthlyPlanId: source,
              title: 'เงินเดือน',
              kind: 'fixed',
              amountSatang: 500000,
              dueDate: const Value('2027-01-31'),
            ),
          );
      await database
          .into(database.incomePlans)
          .insert(
            IncomePlansCompanion.insert(
              monthlyPlanId: source,
              title: 'รายรับพิเศษ',
              kind: 'oneTime',
              amountSatang: 100000,
              dueDate: const Value('2027-01-25'),
            ),
          );
      await income.saveReceipt(
        planId: recurringId,
        amount: Money.fromBaht(5000),
        date: DateTime(2027, 1, 31),
      );
      await database
          .into(database.expenseRecords)
          .insert(
            ExpenseRecordsCompanion.insert(
              monthlyPlanId: source,
              date: '2027-01-20',
              name: 'รายจ่ายจริง',
              category: 'ทั่วไป',
              actualSatang: 1000,
              payer: 'self',
            ),
          );
      for (final kind in [ExpenseKind.budget, ExpenseKind.oneTime]) {
        await expenses.save(
          monthlyPlanId: source,
          name: kind.name,
          category: 'เดินทาง',
          version: ExpensePlanVersion(
            effectiveFrom: january.firstDay,
            rule: ExpenseRule(
              kind: kind,
              startsOn: january.firstDay,
              endsOn: kind == ExpenseKind.oneTime
                  ? january.firstDay
                  : january.lastDay,
              termsByDayType: {
                2: (amount: Money.fromBaht(50), payer: ExpensePayer.family),
              },
            ),
          ),
        );
      }

      final draft = await service.copyPreviousSettings(february);
      expect(draft, isNotNull);
      final target = await service.create(draft!);
      expect(target.notes, isNull);
      final copiedCalendar = await calendar.load(february);
      expect(copiedCalendar.weekdays, {DateTime.monday: 2});
      expect(copiedCalendar.overrides, isEmpty);
      final copiedIncome = (await income.load(february)).entries.single;
      expect(copiedIncome.plan.title, 'เงินเดือน');
      expect(copiedIncome.plan.dueDate, '2027-02-28');
      expect(copiedIncome.receipts, isEmpty);
      final expense = (await expenses.load(february)).entries.single;
      expect(expense.plan.name, ExpenseKind.budget.name);
      expect(expense.occurrences, hasLength(4));
      expect(expense.occurrences.first.terms.payer, ExpensePayer.family);
      expect(
        (await database.select(database.expenseRecords).getSingle())
            .monthlyPlanId,
        source,
      );
      await expectLater(service.delete(source), throwsA(isA<AppException>()));
      expect(await database.monthlyPlanDao.getById(source), isNotNull);
    },
  );
}
