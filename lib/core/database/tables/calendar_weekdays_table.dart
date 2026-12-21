import 'package:drift/drift.dart';
import 'package:spendflow/core/database/tables/day_types_table.dart';
import 'package:spendflow/core/database/tables/monthly_plans_table.dart';

@DataClassName('CalendarWeekdayRow')
class CalendarWeekdays extends Table {
  IntColumn get monthlyPlanId =>
      integer().references(MonthlyPlans, #id, onDelete: KeyAction.cascade)();
  // ignore: recursive_getters
  IntColumn get weekday => integer().check(weekday.isBetweenValues(1, 7))();
  IntColumn get dayTypeId => integer().references(DayTypes, #id)();

  @override
  Set<Column> get primaryKey => {monthlyPlanId, weekday};
}
