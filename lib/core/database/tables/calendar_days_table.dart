import 'package:drift/drift.dart';
import 'package:spendflow/core/database/tables/day_types_table.dart';
import 'package:spendflow/core/database/tables/monthly_plans_table.dart';

@DataClassName('CalendarDayRow')
class CalendarDays extends Table {
  IntColumn get monthlyPlanId =>
      integer().references(MonthlyPlans, #id, onDelete: KeyAction.cascade)();
  TextColumn get date => text().withLength(min: 10, max: 10)();
  IntColumn get dayTypeId => integer().references(DayTypes, #id)();

  @override
  Set<Column> get primaryKey => {monthlyPlanId, date};
}
