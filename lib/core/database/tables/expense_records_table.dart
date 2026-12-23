import 'package:drift/drift.dart';
import 'package:spendflow/core/database/tables/expense_plans_table.dart';
import 'package:spendflow/core/database/tables/monthly_plans_table.dart';

@DataClassName('ExpenseRecordRow')
class ExpenseRecords extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get monthlyPlanId =>
      integer().references(MonthlyPlans, #id, onDelete: KeyAction.restrict)();
  IntColumn get expensePlanId => integer().nullable().references(
    ExpensePlans,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get date => text().withLength(min: 10, max: 10)();
  TextColumn get name => text().withLength(min: 1, max: 100)();
  TextColumn get category => text().withLength(min: 1, max: 100)();
  IntColumn get actualSatang => integer()();
  TextColumn get payer => text()();
  TextColumn get notes => text().nullable()();
  BoolColumn get isAutomatic => boolean().withDefault(const Constant(false))();

  @override
  List<Set<Column>> get uniqueKeys => [
    {expensePlanId, date},
  ];
}
