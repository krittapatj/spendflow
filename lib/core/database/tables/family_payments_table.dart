import 'package:drift/drift.dart';
import 'package:spendflow/core/database/tables/monthly_plans_table.dart';

@DataClassName('FamilyPaymentRow')
class FamilyPayments extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get monthlyPlanId =>
      integer().references(MonthlyPlans, #id, onDelete: KeyAction.restrict)();
  TextColumn get date => text().withLength(min: 10, max: 10)();
  IntColumn get amountSatang => integer()();
  TextColumn get notes => text().nullable()();
}
