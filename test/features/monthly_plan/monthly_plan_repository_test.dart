import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendflow/core/database/app_database.dart';
import 'package:spendflow/core/errors/validation_exception.dart';
import 'package:spendflow/features/monthly_plan/data/repositories/drift_monthly_plan_repository.dart';
import 'package:spendflow/features/monthly_plan/domain/entities/family_mode.dart';
import 'package:spendflow/features/monthly_plan/domain/entities/monthly_plan_draft.dart';
import 'package:spendflow/features/monthly_plan/domain/entities/monthly_plan_exception.dart';
import 'package:spendflow/features/monthly_plan/domain/services/monthly_plan_service.dart';
import 'package:spendflow/shared/domain/value_objects/year_month.dart';

import '../../helpers/fake_app_clock.dart';

void main() {
  late FakeAppClock clock;
  late DriftMonthlyPlanRepository repository;
  late MonthlyPlanService service;
  final december = YearMonth(year: 2026, month: 12);
  final january = YearMonth(year: 2027, month: 1);

  setUp(() {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(database.close);
    clock = FakeAppClock(DateTime(2026, 12, 11, 12));
    repository = DriftMonthlyPlanRepository(database.monthlyPlanDao, clock);
    service = MonthlyPlanService(repository);
  });

  test(
    'creates, edits and deletes plans while watching newest first',
    () async {
      final changes = StreamIterator(repository.watchAll());
      addTearDown(changes.cancel);
      expect(await changes.moveNext(), isTrue);
      expect(changes.current, isEmpty);

      final decemberPlan = await service.create(
        MonthlyPlanDraft(yearMonth: december, notes: ' ธันวาคม '),
      );
      expect(await changes.moveNext(), isTrue);
      expect(changes.current.single.notes, 'ธันวาคม');
      expect(decemberPlan.familyMode, FamilyMode.offset);
      expect(decemberPlan.familyPayerName, 'แม่');
      expect(decemberPlan.createdAt, clock.now());

      final januaryPlan = await service.create(
        MonthlyPlanDraft(yearMonth: january),
      );
      expect(await changes.moveNext(), isTrue);
      expect(changes.current.map((plan) => plan.yearMonth), [
        january,
        december,
      ]);

      clock.currentDateTime = DateTime(2026, 12, 12);
      final updated = await service.update(
        decemberPlan.id,
        MonthlyPlanDraft(
          yearMonth: december,
          familyMode: FamilyMode.selfPaid,
          familyPayerName: ' พี่ ',
          notes: '  ',
        ),
      );
      expect(updated.id, decemberPlan.id);
      expect(updated.createdAt, decemberPlan.createdAt);
      expect(updated.updatedAt, clock.now());
      expect(updated.familyMode, FamilyMode.selfPaid);
      expect(updated.familyPayerName, 'พี่');
      expect(updated.notes, isNull);
      expect(await changes.moveNext(), isTrue);
      expect(changes.current.last.familyMode, FamilyMode.selfPaid);

      await service.delete(decemberPlan.id);
      expect(await changes.moveNext(), isTrue);
      expect(changes.current.single.id, januaryPlan.id);
      expect(await repository.findById(decemberPlan.id), isNull);
    },
  );

  test('only copies settings from the immediately preceding month', () async {
    final source = await service.create(
      MonthlyPlanDraft(
        yearMonth: december,
        familyMode: FamilyMode.transfer,
        familyPayerName: 'พ่อ',
        notes: 'เดือนนี้เท่านั้น',
      ),
    );

    final copied = await service.copyPreviousSettings(january);
    expect(copied?.yearMonth, january);
    expect(copied?.familyMode, FamilyMode.transfer);
    expect(copied?.familyPayerName, 'พ่อ');
    expect(copied?.notes, isNull);
    expect(await service.findByMonth(january), isNull);
    expect(await service.copyPreviousSettings(january.nextMonth), isNull);
    expect(
      await service.copyPreviousSettings(YearMonth(year: 1, month: 1)),
      isNull,
    );

    await service.create(
      MonthlyPlanDraft(
        yearMonth: copied!.yearMonth,
        familyMode: copied.familyMode,
        familyPayerName: 'พี่',
      ),
    );
    expect((await service.findByMonth(december))?.familyPayerName, 'พ่อ');
    expect((await repository.findById(source.id))?.notes, 'เดือนนี้เท่านั้น');
  });

  test('concurrent creates yield one plan and a typed duplicate', () async {
    final results = await Future.wait([
      for (final payer in ['พ่อ', 'แม่'])
        service
            .create(
              MonthlyPlanDraft(yearMonth: december, familyPayerName: payer),
            )
            .then<Object>((plan) => plan, onError: (Object error) => error),
    ]);

    final plans = await repository.watchAll().first;
    expect(plans, hasLength(1));
    expect(results.whereType<DuplicateMonthlyPlanException>(), hasLength(1));
  });

  test('rejects invalid drafts and edits that move an existing plan', () async {
    for (final draft in [
      MonthlyPlanDraft(yearMonth: december, familyPayerName: '   '),
      MonthlyPlanDraft(
        yearMonth: december,
        familyPayerName: 'a' * (MonthlyPlanDraft.maxFamilyPayerNameLength + 1),
      ),
      MonthlyPlanDraft(
        yearMonth: december,
        notes: 'a' * (MonthlyPlanDraft.maxNotesLength + 1),
      ),
    ]) {
      await expectLater(
        service.create(draft),
        throwsA(isA<ValidationException>()),
      );
    }
    expect(await repository.watchAll().first, isEmpty);

    final plan = await service.create(MonthlyPlanDraft(yearMonth: december));
    await expectLater(
      service.update(plan.id, MonthlyPlanDraft(yearMonth: january)),
      throwsA(
        isA<ValidationException>().having(
          (error) => error.field,
          'field',
          'yearMonth',
        ),
      ),
    );
    expect((await repository.findById(plan.id))?.yearMonth, december);
  });
}
