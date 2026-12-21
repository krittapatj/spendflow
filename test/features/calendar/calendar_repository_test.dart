import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendflow/core/database/app_database.dart';
import 'package:spendflow/features/calendar/data/calendar_repository.dart';
import 'package:spendflow/shared/domain/value_objects/year_month.dart';

void main() {
  test(
    'applies monthly patterns, date overrides and custom workday types',
    () async {
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(database.close);
      final repository = CalendarRepository(database);
      final month = YearMonth(year: 2027, month: 2);
      final nextMonth = month.nextMonth;
      final plan = await database
          .into(database.monthlyPlans)
          .insert(
            MonthlyPlansCompanion.insert(year: month.year, month: month.month),
          );
      await database
          .into(database.monthlyPlans)
          .insert(
            MonthlyPlansCompanion.insert(
              year: nextMonth.year,
              month: nextMonth.month,
            ),
          );
      await repository.createDayType('อบรม', isWorkDay: true);
      final initial = await repository.load(month);
      final training = initial.dayTypes.singleWhere(
        (type) => type.name == 'อบรม',
      );
      final leave = initial.dayTypes.singleWhere(
        (type) => type.code == 'LEAVE',
      );
      expect(initial.typeFor(DateTime(2027, 2, 1))?.code, 'OFFICE');
      expect(initial.typeFor(DateTime(2027, 2, 6))?.code, 'WEEKEND');

      await repository.setWeekday(plan, DateTime.monday, training.id);
      await repository.setDates(
        planId: plan,
        month: month,
        days: {1, 5, 6},
        typeId: leave.id,
      );
      final saved = await repository.load(month);
      expect(saved.typeFor(DateTime(2027, 2, 1))?.code, 'LEAVE');
      expect(saved.typeFor(DateTime(2027, 2, 5))?.code, 'LEAVE');
      expect(saved.typeFor(DateTime(2027, 2, 6))?.code, 'LEAVE');
      expect(saved.typeFor(DateTime(2027, 2, 8))?.isWorkDay, isTrue);
      expect(saved.typeFor(DateTime(2027, 2, 8))?.name, 'อบรม');
      expect((await repository.load(nextMonth)).weekdays, isEmpty);
      expect((await repository.load(nextMonth)).overrides, isEmpty);

      await repository.setDates(
        planId: plan,
        month: month,
        days: {1},
        typeId: null,
      );
      expect(
        (await repository.load(month)).typeFor(DateTime(2027, 2, 1))?.name,
        'อบรม',
      );
      await expectLater(
        repository.setDates(
          planId: plan,
          month: month,
          days: {2, 29},
          typeId: leave.id,
        ),
        throwsArgumentError,
      );
      expect((await repository.load(month)).overrides, hasLength(2));

      await database.monthlyPlanDao.deleteById(plan);
      expect(await database.select(database.calendarDays).get(), isEmpty);
      expect(await database.select(database.calendarWeekdays).get(), isEmpty);
    },
  );
}
