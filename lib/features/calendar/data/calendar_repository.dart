import 'package:drift/drift.dart';
import 'package:spendflow/core/constants/database_constants.dart';
import 'package:spendflow/core/database/app_database.dart';
import 'package:spendflow/core/utils/date_utils.dart';
import 'package:spendflow/shared/domain/value_objects/year_month.dart';

class CalendarMonth {
  final int? planId;
  final List<DayTypeRow> dayTypes;
  final Map<int, int> weekdays;
  final Map<String, int> overrides;

  const CalendarMonth({
    required this.planId,
    required this.dayTypes,
    required this.weekdays,
    required this.overrides,
  });

  DayTypeRow? typeFor(DateTime date) {
    return _typeById(overrides[AppDateUtils.toIsoDate(date)]) ??
        typeForWeekday(date.weekday);
  }

  DayTypeRow? typeForWeekday(int weekday) {
    final fallback = weekday >= DateTime.saturday
        ? DatabaseConstants.weekendDayCode
        : DatabaseConstants.officeDayCode;
    return _typeById(weekdays[weekday]) ??
        dayTypes.where((type) => type.code == fallback).firstOrNull;
  }

  DayTypeRow? _typeById(int? id) =>
      dayTypes.where((type) => type.id == id).firstOrNull;
}

class CalendarRepository {
  final AppDatabase database;

  const CalendarRepository(this.database);

  Future<CalendarMonth> load(YearMonth month) => database.transaction(() async {
    final types =
        await (database.select(database.dayTypes)..orderBy([
              (type) => OrderingTerm.asc(type.sortOrder),
              (type) => OrderingTerm.asc(type.id),
            ]))
            .get();
    final plan = await database.monthlyPlanDao.getByMonth(
      month.year,
      month.month,
    );
    if (plan == null) {
      return CalendarMonth(
        planId: null,
        dayTypes: types,
        weekdays: const {},
        overrides: const {},
      );
    }

    final days = await (database.select(
      database.calendarDays,
    )..where((day) => day.monthlyPlanId.equals(plan.id))).get();
    final weekdays = await (database.select(
      database.calendarWeekdays,
    )..where((day) => day.monthlyPlanId.equals(plan.id))).get();

    return CalendarMonth(
      planId: plan.id,
      dayTypes: types,
      weekdays: {for (final row in weekdays) row.weekday: row.dayTypeId},
      overrides: {for (final row in days) row.date: row.dayTypeId},
    );
  });

  Future<void> setWeekday(int planId, int weekday, int typeId) {
    return database
        .into(database.calendarWeekdays)
        .insertOnConflictUpdate(
          CalendarWeekdaysCompanion.insert(
            monthlyPlanId: planId,
            weekday: weekday,
            dayTypeId: typeId,
          ),
        );
  }

  Future<void> setDates({
    required int planId,
    required YearMonth month,
    required Set<int> days,
    required int? typeId,
  }) async {
    if (days.isEmpty) return;
    final dates = days.map((day) {
      if (day < 1 || day > month.daysInMonth) {
        throw ArgumentError.value(day, 'day');
      }
      return AppDateUtils.toIsoDate(DateTime(month.year, month.month, day));
    }).toList();

    await database.transaction(() async {
      final plan = await database.monthlyPlanDao.getById(planId);
      if (plan == null ||
          plan.year != month.year ||
          plan.month != month.month) {
        throw StateError('Monthly plan does not match the calendar dates');
      }
      if (typeId == null) {
        await (database.delete(database.calendarDays)..where(
              (day) => day.monthlyPlanId.equals(planId) & day.date.isIn(dates),
            ))
            .go();
        return;
      }

      await database.batch((batch) {
        batch.insertAllOnConflictUpdate(database.calendarDays, [
          for (final date in dates)
            CalendarDaysCompanion.insert(
              monthlyPlanId: planId,
              date: date,
              dayTypeId: typeId,
            ),
        ]);
      });
    });
  }

  Future<void> createDayType(String name, {required bool isWorkDay}) async {
    final normalized = name.trim();
    if (normalized.isEmpty || normalized.length > 100) {
      throw ArgumentError.value(name, 'name');
    }
    await database.transaction(() async {
      final last =
          await (database.select(database.dayTypes)
                ..orderBy([(type) => OrderingTerm.desc(type.id)])
                ..limit(1))
              .getSingleOrNull();
      await database
          .into(database.dayTypes)
          .insert(
            DayTypesCompanion.insert(
              code: 'CUSTOM_${(last?.id ?? 0) + 1}',
              name: normalized,
              isWorkDay: Value(isWorkDay),
              sortOrder: Value((last?.sortOrder ?? 0) + 1),
            ),
          );
    });
  }
}
