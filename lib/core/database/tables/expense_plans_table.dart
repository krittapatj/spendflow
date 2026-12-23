import 'package:drift/drift.dart';
import 'package:spendflow/core/database/tables/expense_categories_table.dart';
import 'package:spendflow/core/database/tables/monthly_plans_table.dart';

@DataClassName('ExpensePlanRow')
class ExpensePlans extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get monthlyPlanId =>
      integer().references(MonthlyPlans, #id, onDelete: KeyAction.cascade)();
  IntColumn get categoryId => integer().references(ExpenseCategories, #id)();
  TextColumn get name => text().withLength(min: 1, max: 100)();
}
