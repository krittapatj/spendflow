import 'package:spendflow/shared/domain/value_objects/year_month.dart';

import 'family_mode.dart';

final class MonthlyPlan {
  final int id;
  final YearMonth yearMonth;
  final FamilyMode familyMode;
  final String familyPayerName;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  const MonthlyPlan({
    required this.id,
    required this.yearMonth,
    required this.familyMode,
    required this.familyPayerName,
    required this.createdAt,
    required this.updatedAt,
    this.notes,
  });
}
