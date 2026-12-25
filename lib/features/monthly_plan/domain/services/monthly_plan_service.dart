import 'package:spendflow/core/errors/validation_exception.dart';
import 'package:spendflow/shared/domain/value_objects/year_month.dart';

import '../entities/monthly_plan.dart';
import '../entities/monthly_plan_draft.dart';
import '../entities/monthly_plan_exception.dart';
import '../repositories/monthly_plan_repository.dart';

final class MonthlyPlanService {
  final MonthlyPlanRepository _repository;

  const MonthlyPlanService(this._repository);

  Future<MonthlyPlan?> findByMonth(YearMonth yearMonth) {
    return _repository.findByMonth(yearMonth);
  }

  Future<MonthlyPlanDraft?> copyPreviousSettings(YearMonth target) async {
    if (target.year == 1 && target.month == 1) {
      return null;
    }

    final source = await _repository.findCopySource(target.previousMonth);
    return source == null
        ? null
        : MonthlyPlanDraft.copySettings(source: source, target: target);
  }

  Future<MonthlyPlan> create(MonthlyPlanDraft draft) async {
    return _repository.create(_validateAndNormalize(draft));
  }

  Future<MonthlyPlan> update(int id, MonthlyPlanDraft draft) async {
    final normalized = _validateAndNormalize(draft);
    final existing = await _repository.findById(id);
    if (existing == null) {
      throw const MonthlyPlanNotFoundException();
    }

    if (existing.yearMonth != draft.yearMonth) {
      throw const ValidationException(
        'ไม่สามารถเปลี่ยนเดือนของแผนเดิมได้',
        field: 'yearMonth',
      );
    }

    return _repository.update(id, normalized);
  }

  Future<void> delete(int id) => _repository.delete(id);

  MonthlyPlanDraft _validateAndNormalize(MonthlyPlanDraft draft) {
    final payerName = draft.familyPayerName.trim();
    if (payerName.isEmpty) {
      throw const ValidationException(
        'กรุณาระบุชื่อผู้สนับสนุน',
        field: 'familyPayerName',
      );
    }

    if (payerName.length > MonthlyPlanDraft.maxFamilyPayerNameLength) {
      throw const ValidationException(
        'ชื่อผู้สนับสนุนต้องไม่เกิน 100 ตัวอักษร',
        field: 'familyPayerName',
      );
    }

    final notes = draft.notes?.trim() ?? '';
    if (notes.length > MonthlyPlanDraft.maxNotesLength) {
      throw const ValidationException(
        'หมายเหตุต้องไม่เกิน 500 ตัวอักษร',
        field: 'notes',
      );
    }

    return MonthlyPlanDraft(
      yearMonth: draft.yearMonth,
      familyMode: draft.familyMode,
      familyPayerName: payerName,
      notes: notes.isEmpty ? null : notes,
      copySourcePlanId: draft.copySourcePlanId,
    );
  }
}
