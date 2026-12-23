import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendflow/core/database/app_database.dart';
import 'package:spendflow/core/errors/app_exception.dart';
import 'package:spendflow/features/calendar/data/calendar_repository.dart';
import 'package:spendflow/features/income/data/income_repository.dart';
import 'package:spendflow/features/income/domain/income_models.dart';
import 'package:spendflow/shared/domain/value_objects/money.dart';
import 'package:spendflow/shared/domain/value_objects/year_month.dart';

import '../../helpers/fake_app_clock.dart';

void main() {
  test(
    'stores income conditions and preserves receipts when a plan is closed',
    () async {
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(database.close);
      final repository = IncomeRepository(
        database,
        CalendarRepository(database),
        FakeAppClock(DateTime(2027, 3, 5)),
      );
      final month = YearMonth(year: 2027, month: 2);
      final planId = await database
          .into(database.monthlyPlans)
          .insert(
            MonthlyPlansCompanion.insert(year: month.year, month: month.month),
          );
      final types = (await repository.load(month)).dayTypes;
      final office = types.singleWhere((type) => type.code == 'OFFICE');
      final rate = IncomeDraft(
        title: 'เบี้ยเลี้ยง',
        kind: IncomeKind.daily,
        amount: Money.fromBaht(125),
        dueDate: null,
        eligibleDayTypeIds: {office.id},
      );
      await repository.savePlan(monthlyPlanId: planId, draft: rate);
      await expectLater(
        repository.savePlan(monthlyPlanId: planId, draft: rate),
        throwsA(isA<AppException>()),
      );
      final saved = await repository.load(month);
      final incomeId = saved.entries.single.plan.id;
      expect(saved.entries.single.draft.eligibleDayTypeIds, {office.id});
      expect(saved.totals.forecast, Money.fromBaht(2500));
      expect(saved.totals.accrued, Money.fromBaht(2500));

      await repository.saveReceipt(
        planId: incomeId,
        amount: Money.fromBaht(300),
        date: DateTime(2027, 3, 1),
      );
      await expectLater(
        repository.saveReceipt(
          planId: incomeId,
          amount: Money.fromBaht(300),
          date: DateTime(2027, 3, 6),
        ),
        throwsA(isA<AppException>()),
      );
      final receipt = (await repository.load(month))
          .entries
          .single
          .receipts
          .single;
      await repository.saveReceipt(
        planId: incomeId,
        amount: Money.fromBaht(450),
        date: DateTime(2027, 3, 2),
        id: receipt.id,
      );
      await repository.setActive(incomeId, false);
      final closed = await repository.load(month);
      expect(closed.totals.forecast, const Money.zero());
      expect(closed.totals.received, const Money.zero());
      expect(closed.entries.single.receipts.single.amountSatang, 45000);
      expect(
        (await repository.load(month.nextMonth)).totals.received,
        Money.fromBaht(450),
      );

      await expectLater(
        repository.deletePlan(incomeId),
        throwsA(isA<AppException>()),
      );
      await repository.deleteReceipt(receipt.id);
      await repository.deletePlan(incomeId);
      expect((await repository.load(month)).entries, isEmpty);
    },
  );
}
