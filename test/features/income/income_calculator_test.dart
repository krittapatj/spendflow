import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendflow/core/database/app_database.dart';
import 'package:spendflow/features/calendar/data/calendar_repository.dart';
import 'package:spendflow/features/income/domain/income_calculator.dart';
import 'package:spendflow/shared/domain/value_objects/money.dart';
import 'package:spendflow/shared/domain/value_objects/year_month.dart';

void main() {
  final month = YearMonth(year: 2027, month: 2);

  test('calculates income using weekly patterns and date overrides', () async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(database.close);
    final calendarRepository = CalendarRepository(database);
    final planId = await database
        .into(database.monthlyPlans)
        .insert(
          MonthlyPlansCompanion.insert(year: month.year, month: month.month),
        );
    final types = (await calendarRepository.load(month)).dayTypes;
    final holiday = types.singleWhere((type) => type.code == 'HOLIDAY');
    final wfh = types.singleWhere((type) => type.code == 'WFH');
    await calendarRepository.setWeekday(planId, DateTime.friday, wfh.id);
    await calendarRepository.setDates(
      planId: planId,
      month: month,
      days: {1},
      typeId: holiday.id,
    );
    await calendarRepository.setDates(
      planId: planId,
      month: month,
      days: {6},
      typeId: wfh.id,
    );
    final calendar = await calendarRepository.load(month);

    final totals = IncomeCalculator.calculate(
      month: month,
      asOf: DateTime(2027, 2, 6, 15),
      dayTypeFor: (date) {
        final type = calendar.typeFor(date);
        return type == null ? null : (id: type.id, isWorkDay: type.isWorkDay);
      },
      dailyRates: [
        const DailyIncomeRate(Money.fromSatang(12550)),
        DailyIncomeRate(
          const Money.fromSatang(5000),
          eligibleDayTypeIds: {wfh.id},
        ),
      ],
      scheduled: [
        (amount: Money.fromBaht(1000), dueDate: DateTime(2027, 2, 6)),
        (amount: Money.fromBaht(200), dueDate: DateTime(2027, 2, 7)),
      ],
      receipts: [
        (amount: Money.fromBaht(300), receivedDate: DateTime(2027, 2, 6, 20)),
        (amount: Money.fromBaht(500), receivedDate: DateTime(2027, 2, 7)),
        (amount: Money.fromBaht(50), receivedDate: DateTime(2027, 1, 31)),
      ],
    );

    expect(totals.forecast, const Money.fromSatang(396000));
    expect(totals.accrued, const Money.fromSatang(155200));
    expect(totals.received, Money.fromBaht(300));
  });

  test('a future month forecasts income without accruing it', () {
    final totals = IncomeCalculator.calculate(
      month: month,
      asOf: DateTime(2027, 1, 31),
      dayTypeFor: (_) => (id: 1, isWorkDay: true),
      dailyRates: [DailyIncomeRate(Money.fromBaht(10))],
      scheduled: [(amount: Money.fromBaht(100), dueDate: DateTime(2027, 2, 1))],
    );

    expect(totals.forecast, Money.fromBaht(380));
    expect(totals.accrued, const Money.zero());
    expect(totals.received, const Money.zero());
  });
}
