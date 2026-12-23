import 'package:drift/drift.dart';
import 'package:spendflow/core/database/tables/income_plans_table.dart';

@DataClassName('IncomeReceiptRow')
class IncomeReceipts extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get incomePlanId =>
      integer().references(IncomePlans, #id, onDelete: KeyAction.restrict)();
  IntColumn get amountSatang => integer()();
  TextColumn get receivedDate => text().withLength(min: 10, max: 10)();
}
