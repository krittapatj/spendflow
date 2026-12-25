import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendflow/core/database/app_database.dart';
import 'package:spendflow/core/errors/app_exception.dart';
import 'package:spendflow/features/calendar/data/calendar_repository.dart';
import 'package:spendflow/features/expense/data/expense_plan_repository.dart';
import 'package:spendflow/features/expense/data/expense_tracking_repository.dart';
import 'package:spendflow/features/expense/domain/expense_planner.dart';
import 'package:spendflow/features/family/data/family_repository.dart';
import 'package:spendflow/features/income/data/income_repository.dart';
import 'package:spendflow/features/income/domain/income_models.dart';
import 'package:spendflow/features/monthly_plan/domain/entities/family_mode.dart';
import 'package:spendflow/shared/domain/value_objects/money.dart';
import 'package:spendflow/shared/domain/value_objects/year_month.dart';

import '../../helpers/fake_app_clock.dart';

void main() {
  test('self-paid days reject new family charges outside the plan but preserve history', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final clock = FakeAppClock(DateTime(2027, 2, 10));
    final calendar = CalendarRepository(db);
    final tracking = ExpenseTrackingRepository(
      db,
      ExpensePlanRepository(db, calendar),
      clock,
    );
    final family = FamilyRepository(
      db,
      tracking,
      IncomeRepository(db, calendar, clock),
      clock,
    );
    final month = YearMonth(year: 2027, month: 2);
    await db
        .into(db.monthlyPlans)
        .insert(MonthlyPlansCompanion.insert(year: 2027, month: 2));
    Future<void> charge(int day, ExpensePayer payer, {int? id}) =>
        tracking.save(
          date: DateTime(2027, 2, day),
          amount: Money.fromBaht(10),
          name: 'Taxi',
          category: 'Travel',
          payer: payer,
          notes: '',
          recordId: id,
        );
    await charge(4, ExpensePayer.family);
    await family.setMode(month, DateTime(2027, 2, 4), FamilyMode.selfPaid);
    await charge(3, ExpensePayer.family);
    await expectLater(
      charge(5, ExpensePayer.family),
      throwsA(isA<AppException>()),
    );
    await charge(5, ExpensePayer.self);
    final lines = (await tracking.load(month)).lines;
    expect(lines.map((l) => l.payer), [
      ExpensePayer.family,
      ExpensePayer.family,
      ExpensePayer.self,
    ]);
    await charge(4, ExpensePayer.family, id: lines[1].actual!.id);
    await expectLater(
      charge(5, ExpensePayer.family, id: lines.last.actual!.id),
      throwsA(isA<AppException>()),
    );
  });

  test('applies offset and transfer by date and persists repayment in the original month', () async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(database.close);
    final month = YearMonth(year: 2027, month: 2);
    final id = await database
        .into(database.monthlyPlans)
        .insert(
          MonthlyPlansCompanion.insert(
            year: month.year,
            month: month.month,
            familyMode: const Value('offset'),
          ),
        );
    final calendar = CalendarRepository(database);
    final clock = FakeAppClock(DateTime(2027, 3, 4));
    final plans = ExpensePlanRepository(database, calendar);
    final tracking = ExpenseTrackingRepository(database, plans, clock);
    final income = IncomeRepository(database, calendar, clock);
    final family = FamilyRepository(database, tracking, income, clock);
    await plans.save(
      monthlyPlanId: id,
      name: 'ค่าเดินทาง',
      category: 'เดินทาง',
      version: ExpensePlanVersion(
        effectiveFrom: month.firstDay,
        rule: ExpenseRule(
          kind: ExpenseKind.fixed,
          startsOn: month.firstDay,
          endsOn: DateTime(2027, 2, 3),
          defaultTerms: (
            amount: Money.fromBaht(100),
            payer: ExpensePayer.family,
          ),
        ),
      ),
    );
    await income.savePlan(
      monthlyPlanId: id,
      draft: IncomeDraft(
        title: 'เงินสนับสนุน',
        kind: IncomeKind.fixed,
        amount: Money.fromBaht(50),
        dueDate: month.firstDay,
        isFamilySupport: true,
      ),
    );
    final supportId = (await income.load(month)).entries.single.plan.id;
    await income.saveReceipt(
      planId: supportId,
      amount: Money.fromBaht(50),
      date: DateTime(2027, 3, 1),
    );
    await family.setMode(month, DateTime(2027, 2, 2), FamilyMode.transfer);
    await family.setMode(month, DateTime(2027, 2, 3), FamilyMode.selfPaid);

    final initial = (await family.load(month))!;
    expect(initial.forecast.due, Money.fromBaht(150));
    expect(initial.actual.gross, Money.fromBaht(200));
    final self = (await tracking.load(month)).lines
        .singleWhere((line) => line.date.day == 3);
    expect(self.payer, ExpensePayer.self);
    await expectLater(
      family.recordPayment(
        month,
        DateTime(2027, 3, 3),
        Money.fromBaht(151),
        '',
      ),
      throwsA(isA<AppException>()),
    );
    await family.recordPayment(
      month,
      DateTime(2027, 3, 3),
      Money.fromBaht(120),
      'โอนแล้ว',
    );
    final recorded = (await family.load(month))!;
    expect(recorded.remaining, Money.fromBaht(30));
    expect(recorded.payments.single.monthlyPlanId, id);
    expect(recorded.payments.single.date, '2027-03-03');
    expect(await family.load(month.nextMonth), isNull);
    // BR-07-11. Correct a previously paid expense without losing the transfer.
    final line = (await tracking.load(month)).lines
        .singleWhere((e) => e.date.day == 2);
    await tracking.save(
      date: line.date,
      recordId: line.actual!.id,
      amount: Money.fromBaht(20),
      name: line.name,
      category: line.category,
      payer: line.payer,
      notes: 'แก้ยอดจริง',
    );
    final corrected = (await family.load(month))!;
    expect(corrected.remaining.satang, 0);
    expect(corrected.excess, Money.fromBaht(50));
    expect(corrected.payments.single.id, recorded.payments.single.id);
  });
}
