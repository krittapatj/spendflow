import 'package:drift/drift.dart';
import 'package:spendflow/core/database/tables/monthly_plans_table.dart';

@DataClassName('IncomePlanRow')
class IncomePlans extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get monthlyPlanId =>
      integer().references(MonthlyPlans, #id, onDelete: KeyAction.cascade)();
  TextColumn get title => text().withLength(min: 1, max: 100)();
  TextColumn get kind => text()();
  IntColumn get amountSatang => integer()();
  TextColumn get dueDate => text().nullable()();
  BoolColumn get allWorkdays => boolean().withDefault(const Constant(true))();
  BoolColumn get isFamilySupport =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();

  @override
  List<Set<Column>> get uniqueKeys => [
    {monthlyPlanId, title, kind},
  ];
}
