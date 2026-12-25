import 'package:drift/drift.dart';
import 'package:spendflow/core/clock/app_clock.dart';
import 'package:spendflow/core/database/app_database.dart';
import 'package:spendflow/core/database/daos/monthly_plan_dao.dart';
import 'package:spendflow/core/errors/app_exception.dart';
import 'package:spendflow/features/family/data/family_mode_history.dart';
import 'package:spendflow/features/monthly_plan/data/monthly_configuration_copier.dart';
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
  Future<MonthlyPlan?> findCopySource(YearMonth yearMonth) =>
      _dao.attachedDatabase.transaction(() async {
        final row = await _dao.getByMonth(yearMonth.year, yearMonth.month);
        if (row == null) return null;
        final history = await FamilyModeHistory.load(
          _dao.attachedDatabase,
          row,
        );
        return _toDomain(row, mode: history.modeOn(yearMonth.lastDay));
      });

  @override
  Future<MonthlyPlan> create(MonthlyPlanDraft draft) =>
      _dao.attachedDatabase.transaction(() async {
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

        if (draft.copySourcePlanId case final sourceId?) {
          final source = await _dao.getById(sourceId);
          final target = draft.yearMonth;
          if (source == null ||
              (target.year == 1 && target.month == 1) ||
              YearMonth(year: source.year, month: source.month) !=
                  target.previousMonth) {
            throw const AppException('ไม่พบแผนเดือนก่อนสำหรับคัดลอก');
          }
          await MonthlyConfigurationCopier(_dao.attachedDatabase)
              .copy(source, row);
        }
        return _toDomain(row);
      });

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
  Future<void> delete(int id) => _dao.attachedDatabase.transaction(() async {
    final database = _dao.attachedDatabase;
    final history = await database
        .customSelect(
          'SELECT EXISTS(SELECT 1 FROM expense_records WHERE monthly_plan_id = ?) '
          'OR EXISTS(SELECT 1 FROM family_payments WHERE monthly_plan_id = ?) '
          'OR EXISTS(SELECT 1 FROM income_receipts JOIN income_plans '
          'ON income_plans.id = income_receipts.income_plan_id '
          'WHERE income_plans.monthly_plan_id = ?) AS has_history',
          variables: [Variable(id), Variable(id), Variable(id)],
        )
        .getSingle();
    if (history.read<int>('has_history') != 0) {
      throw const AppException(
        'แผนนี้มีประวัติรับจ่ายหรือชำระแล้ว จึงลบไม่ได้',
      );
    }
    await _dao.deleteById(id);
  });

  MonthlyPlan? _toDomainOrNull(MonthlyPlanRow? row) {
    return row == null ? null : _toDomain(row);
  }

  MonthlyPlan _toDomain(MonthlyPlanRow row, {FamilyMode? mode}) {
    return MonthlyPlan(
      id: row.id,
      yearMonth: YearMonth(year: row.year, month: row.month),
      familyMode: mode ?? FamilyMode.fromValue(row.familyMode),
      familyPayerName: row.familyPayerName,
      notes: row.notes,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }
}
