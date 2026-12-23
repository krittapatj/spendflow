import 'package:drift/drift.dart';
import 'package:spendflow/core/database/tables/expense_plans_table.dart';

@DataClassName('ExpenseVersionRow')
class ExpensePlanVersions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get expensePlanId =>
      integer().references(ExpensePlans, #id, onDelete: KeyAction.cascade)();
  TextColumn get effectiveFrom => text().withLength(min: 10, max: 10)();
  BoolColumn get isActive => boolean()();
  TextColumn get kind => text().nullable()();
  TextColumn get startsOn => text().nullable()();
  TextColumn get endsOn => text().nullable()();
  IntColumn get weekdaysMask => integer().nullable()();
  IntColumn get defaultSatang => integer().nullable()();
  TextColumn get defaultPayer => text().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {expensePlanId, effectiveFrom},
  ];
}
