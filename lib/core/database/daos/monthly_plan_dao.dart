import 'package:drift/drift.dart';
import 'package:spendflow/core/database/app_database.dart';
import 'package:spendflow/core/database/tables/monthly_plans_table.dart';

part 'monthly_plan_dao.g.dart';

@DriftAccessor(tables: [MonthlyPlans])
class MonthlyPlanDao extends DatabaseAccessor<AppDatabase>
    with _$MonthlyPlanDaoMixin {
  MonthlyPlanDao(super.attachedDatabase);

  Stream<List<MonthlyPlanRow>> watchAll() {
    return (select(monthlyPlans)..orderBy([
          (plan) => OrderingTerm.desc(plan.year),
          (plan) => OrderingTerm.desc(plan.month),
        ]))
        .watch();
  }

  Future<MonthlyPlanRow?> getById(int id) => _selectById(id).getSingleOrNull();

  Stream<MonthlyPlanRow?> watchById(int id) =>
      _selectById(id).watchSingleOrNull();

  SimpleSelectStatement<$MonthlyPlansTable, MonthlyPlanRow> _selectById(
    int id,
  ) {
    return select(monthlyPlans)..where((plan) => plan.id.equals(id));
  }

  Future<MonthlyPlanRow?> getByMonth(int year, int month) {
    return (select(monthlyPlans)
          ..where((plan) => plan.year.equals(year) & plan.month.equals(month)))
        .getSingleOrNull();
  }

  Future<MonthlyPlanRow?> insertPlan(MonthlyPlansCompanion plan) {
    return into(monthlyPlans).insertReturningOrNull(
      plan,
      onConflict: DoNothing(target: [monthlyPlans.year, monthlyPlans.month]),
    );
  }

  Future<MonthlyPlanRow?> updatePlan(
    int id,
    MonthlyPlansCompanion changes,
  ) async {
    final updated = await (update(
      monthlyPlans,
    )..where((plan) => plan.id.equals(id))).writeReturning(changes);
    return updated.singleOrNull;
  }

  Future<bool> deleteById(int id) async {
    final deleted = await (delete(
      monthlyPlans,
    )..where((plan) => plan.id.equals(id))).go();
    return deleted > 0;
  }
}
