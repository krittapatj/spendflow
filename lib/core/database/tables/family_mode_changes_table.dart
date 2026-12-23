import 'package:drift/drift.dart';
import 'package:spendflow/core/database/tables/monthly_plans_table.dart';

@DataClassName('FamilyModeChangeRow')
class FamilyModeChanges extends Table {
  IntColumn get monthlyPlanId =>
      integer().references(MonthlyPlans, #id, onDelete: KeyAction.cascade)();
  TextColumn get effectiveFrom => text().withLength(min: 10, max: 10)();
  TextColumn get mode => text()();

  @override
  Set<Column> get primaryKey => {monthlyPlanId, effectiveFrom};
}
