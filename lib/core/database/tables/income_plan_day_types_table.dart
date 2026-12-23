import 'package:drift/drift.dart';
import 'package:spendflow/core/database/tables/day_types_table.dart';
import 'package:spendflow/core/database/tables/income_plans_table.dart';

class IncomePlanDayTypes extends Table {
  IntColumn get incomePlanId =>
      integer().references(IncomePlans, #id, onDelete: KeyAction.cascade)();
  IntColumn get dayTypeId => integer().references(DayTypes, #id)();

  @override
  Set<Column> get primaryKey => {incomePlanId, dayTypeId};
}
