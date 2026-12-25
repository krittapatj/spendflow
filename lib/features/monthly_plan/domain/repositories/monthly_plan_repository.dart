import 'package:spendflow/shared/domain/value_objects/year_month.dart';

import '../entities/monthly_plan.dart';
import '../entities/monthly_plan_draft.dart';

abstract interface class MonthlyPlanRepository {
  Stream<List<MonthlyPlan>> watchAll();

  Stream<MonthlyPlan?> watchById(int id);

  Future<MonthlyPlan?> findById(int id);

  Future<MonthlyPlan?> findByMonth(YearMonth yearMonth);

  /// Settings in force on the last day, for the next month's draft.
  Future<MonthlyPlan?> findCopySource(YearMonth yearMonth);

  Future<MonthlyPlan> create(MonthlyPlanDraft draft);

  Future<MonthlyPlan> update(int id, MonthlyPlanDraft draft);

  Future<void> delete(int id);
}
