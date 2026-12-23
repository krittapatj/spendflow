import 'package:drift/drift.dart';
import 'package:spendflow/core/database/tables/day_types_table.dart';
import 'package:spendflow/core/database/tables/expense_plan_versions_table.dart';

@DataClassName('ExpenseRuleRow')
class ExpensePlanRules extends Table {
  IntColumn get versionId => integer().references(
    ExpensePlanVersions,
    #id,
    onDelete: KeyAction.cascade,
  )();
  IntColumn get dayTypeId => integer().references(DayTypes, #id)();
  IntColumn get amountSatang => integer()();
  TextColumn get payer => text()();

  @override
  Set<Column> get primaryKey => {versionId, dayTypeId};
}
