import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendflow/core/database/app_database.dart';
import 'package:spendflow/core/errors/app_exception.dart';
import 'package:spendflow/features/calendar/data/calendar_repository.dart';
import 'package:spendflow/features/expense/data/expense_plan_repository.dart';
import 'package:spendflow/features/expense/data/expense_tracking_repository.dart';
import 'package:spendflow/features/expense/domain/expense_planner.dart';
import 'package:spendflow/shared/domain/value_objects/money.dart';
import 'package:spendflow/shared/domain/value_objects/year_month.dart';

import '../../helpers/fake_app_clock.dart';

void main() {
  test(
    'generates due expenses once and preserves corrections and zero receipts',
    () async {
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(database.close);
      final plans = ExpensePlanRepository(
        database,
        CalendarRepository(database),
      );
      final clock = FakeAppClock(DateTime(2027, 2, 2));
      final repository = ExpenseTrackingRepository(database, plans, clock);
      final month = YearMonth(year: 2027, month: 2);
      final monthId = await database
          .into(database.monthlyPlans)
          .insert(
            MonthlyPlansCompanion.insert(year: month.year, month: month.month),
          );
      setUpPlan(String name, ExpenseKind kind, ExpensePayer payer) =>
          plans.save(
            monthlyPlanId: monthId,
            name: name,
            category: 'ทั่วไป',
            version: ExpensePlanVersion(
              effectiveFrom: month.firstDay,
              rule: ExpenseRule(
                kind: kind,
                startsOn: month.firstDay,
                endsOn: DateTime(2027, 2, 3),
                defaultTerms: (amount: Money.fromBaht(100), payer: payer),
              ),
            ),
          );
      await setUpPlan('เดินทาง', ExpenseKind.budget, ExpensePayer.self);
      await setUpPlan(
        'ค่าเดินทางร่วม',
        ExpenseKind.budget,
        ExpensePayer.family,
      );
      await setUpPlan('ค่าบริการ', ExpenseKind.fixed, ExpensePayer.self);

      await repository.synchronize();
      final ledger = await repository.load(month);
      final recorded = ledger.lines.where((line) => line.actual != null);
      expect(recorded, hasLength(4));
      expect(
        ledger.lines
            .where((line) => line.date.day == 3)
            .every((line) => line.actual == null),
        isTrue,
      );
      final fixed = recorded.firstWhere((line) => line.name == 'ค่าบริการ');
      final pending = ledger.lines.firstWhere(
        (line) => line.name == 'เดินทาง' && line.date.day == 1,
      );
      expect(pending.actual, isNull);

      Future<void> save(ExpenseLine line, Money amount) => repository.save(
        date: line.date,
        amount: amount,
        name: line.name,
        category: line.category,
        payer: line.payer,
        notes: 'ตรวจแล้ว',
        planId: line.planId,
        recordId: line.actual?.id,
      );
      await save(fixed, Money.fromBaht(90));
      await save(pending, const Money.zero());
      final reloaded = await repository.load(month);
      expect(
        reloaded.lines
            .singleWhere((line) => line.actual?.id == fixed.actual?.id)
            .actual
            ?.actualSatang,
        9000,
      );
      expect(
        reloaded.lines
            .singleWhere((line) => line.name == 'เดินทาง' && line.date.day == 1)
            .actual
            ?.actualSatang,
        0,
      );
      expect(
        await database.select(database.expenseRecords).get(),
        hasLength(5),
      );
      await expectLater(
        save(
          reloaded.lines.firstWhere((line) => line.date.day == 3),
          Money.fromBaht(40),
        ),
        throwsA(isA<AppException>()),
      );
    },
  );
}
