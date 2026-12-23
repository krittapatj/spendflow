import 'package:drift/drift.dart';
import 'package:spendflow/core/database/app_database.dart';
import 'package:spendflow/core/utils/date_utils.dart';
import 'package:spendflow/features/monthly_plan/domain/entities/family_mode.dart';

final class FamilyModeHistory {
  const FamilyModeHistory(this.initial, this.changes);

  final FamilyMode initial;
  final List<FamilyModeChangeRow> changes;

  static Future<FamilyModeHistory> load(
    AppDatabase database,
    MonthlyPlanRow plan,
  ) async {
    final rows =
        await (database.select(database.familyModeChanges)
              ..where((row) => row.monthlyPlanId.equals(plan.id))
              ..orderBy([(row) => OrderingTerm.asc(row.effectiveFrom)]))
            .get();
    return FamilyModeHistory(FamilyMode.fromValue(plan.familyMode), rows);
  }

  FamilyMode modeOn(DateTime date) {
    final day = AppDateUtils.toIsoDate(date);
    return changes.reversed
            .where((change) => change.effectiveFrom.compareTo(day) <= 0)
            .map((change) => FamilyMode.fromValue(change.mode))
            .firstOrNull ??
        initial;
  }
}
