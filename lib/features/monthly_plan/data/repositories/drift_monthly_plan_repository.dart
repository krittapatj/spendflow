import 'package:drift/drift.dart';
import 'package:spendflow/core/clock/app_clock.dart';
import 'package:spendflow/core/database/app_database.dart';
import 'package:spendflow/core/database/daos/monthly_plan_dao.dart';
import 'package:spendflow/shared/domain/value_objects/year_month.dart';

import '../../domain/entities/family_mode.dart';
import '../../domain/entities/monthly_plan.dart';
import '../../domain/entities/monthly_plan_draft.dart';
import '../../domain/entities/monthly_plan_exception.dart';
import '../../domain/repositories/monthly_plan_repository.dart';

final class DriftMonthlyPlanRepository implements MonthlyPlanRepository {
  final MonthlyPlanDao _dao;
  final AppClock _clock;

  const DriftMonthlyPlanRepository(this._dao, this._clock);

  @override
  Stream<List<MonthlyPlan>> watchAll() {
    return _dao.watchAll().map((rows) => rows.map(_toDomain).toList());
  }

  @override
  Stream<MonthlyPlan?> watchById(int id) {
    return _dao.watchById(id).map(_toDomainOrNull);
  }

  @override
  Future<MonthlyPlan?> findById(int id) async {
    return _toDomainOrNull(await _dao.getById(id));
  }

  @override
  Future<MonthlyPlan?> findByMonth(YearMonth yearMonth) async {
    return _toDomainOrNull(
      await _dao.getByMonth(yearMonth.year, yearMonth.month),
    );
  }

  @override
  Future<MonthlyPlan> create(MonthlyPlanDraft draft) async {
    final now = _clock.now();
    final row = await _dao.insertPlan(
      MonthlyPlansCompanion.insert(
        year: draft.yearMonth.year,
        month: draft.yearMonth.month,
        createdAt: Value(now),
        updatedAt: Value(now),
        familyMode: Value(draft.familyMode.value),
        familyPayerName: Value(draft.familyPayerName),
        notes: Value(draft.notes),
      ),
    );

    if (row == null) {
      throw const DuplicateMonthlyPlanException();
    }

    return _toDomain(row);
  }

  @override
  Future<MonthlyPlan> update(int id, MonthlyPlanDraft draft) async {
    final row = await _dao.updatePlan(
      id,
      MonthlyPlansCompanion(
        updatedAt: Value(_clock.now()),
        familyMode: Value(draft.familyMode.value),
        familyPayerName: Value(draft.familyPayerName),
        notes: Value(draft.notes),
      ),
    );

    if (row == null) {
      throw const MonthlyPlanNotFoundException();
    }

    return _toDomain(row);
  }

  @override
  Future<void> delete(int id) async {
    await _dao.deleteById(id);
  }

  MonthlyPlan? _toDomainOrNull(MonthlyPlanRow? row) {
    return row == null ? null : _toDomain(row);
  }

  MonthlyPlan _toDomain(MonthlyPlanRow row) {
    return MonthlyPlan(
      id: row.id,
      yearMonth: YearMonth(year: row.year, month: row.month),
      familyMode: FamilyMode.fromValue(row.familyMode),
      familyPayerName: row.familyPayerName,
      notes: row.notes,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }
}
