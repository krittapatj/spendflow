import 'package:spendflow/shared/domain/value_objects/year_month.dart';

import 'family_mode.dart';
import 'monthly_plan.dart';

final class MonthlyPlanDraft {
  static const int maxFamilyPayerNameLength = 100;
  static const int maxNotesLength = 500;

  final YearMonth yearMonth;
  final FamilyMode familyMode;
  final String familyPayerName;
  final String? notes;
  final int? copySourcePlanId;

  const MonthlyPlanDraft({
    required this.yearMonth,
    this.familyMode = FamilyMode.offset,
    this.familyPayerName = 'แม่',
    this.notes,
    this.copySourcePlanId,
  });

  factory MonthlyPlanDraft.fromPlan(MonthlyPlan plan) {
    return MonthlyPlanDraft(
      yearMonth: plan.yearMonth,
      familyMode: plan.familyMode,
      familyPayerName: plan.familyPayerName,
      notes: plan.notes,
    );
  }

  factory MonthlyPlanDraft.copySettings({
    required MonthlyPlan source,
    required YearMonth target,
  }) {
    return MonthlyPlanDraft(
      yearMonth: target,
      familyMode: source.familyMode,
      familyPayerName: source.familyPayerName,
      copySourcePlanId: source.id,
    );
  }
}
