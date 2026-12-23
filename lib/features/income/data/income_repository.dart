import 'package:drift/drift.dart';
import 'package:spendflow/core/clock/app_clock.dart';
import 'package:spendflow/core/database/app_database.dart';
import 'package:spendflow/core/errors/app_exception.dart';
import 'package:spendflow/core/utils/date_utils.dart';
import 'package:spendflow/features/calendar/data/calendar_repository.dart';
import 'package:spendflow/features/income/domain/income_calculator.dart';
import 'package:spendflow/features/income/domain/income_models.dart';
import 'package:spendflow/shared/domain/value_objects/money.dart';
import 'package:spendflow/shared/domain/value_objects/year_month.dart';

typedef IncomeEntry = ({
  IncomePlanRow plan,
  IncomeDraft draft,
  List<IncomeReceiptRow> receipts,
});
typedef IncomeMonth = ({
  int? planId,
  List<IncomeEntry> entries,
  List<DayTypeRow> dayTypes,
  MonthlyIncomeTotals totals,
  Money supportForecast,
  Money supportReceived,
});

class IncomeRepository {
  const IncomeRepository(this._database, this._calendar, this._clock);

  final AppDatabase _database;
  final CalendarRepository _calendar;
  final AppClock _clock;

  Future<IncomeMonth> load(YearMonth month) => _database.transaction(() async {
    final calendar = await _calendar.load(month);
    final planId = calendar.planId;
    final plans = planId == null
        ? <IncomePlanRow>[]
        : await (_database.select(_database.incomePlans)
                ..where((row) => row.monthlyPlanId.equals(planId))
                ..orderBy([(row) => OrderingTerm.asc(row.id)]))
              .get();
    final planIds = plans.map((row) => row.id).toList();

    final dayTypesByPlan = <int, Set<int>>{};
    if (planIds.isNotEmpty) {
      final rules = await (_database.select(
        _database.incomePlanDayTypes,
      )..where((row) => row.incomePlanId.isIn(planIds))).get();
      for (final rule in rules) {
        (dayTypesByPlan[rule.incomePlanId] ??= {}).add(rule.dayTypeId);
      }
    }

    final receipts =
        await (_database.select(_database.incomeReceipts)
              ..where(
                (row) =>
                    row.receivedDate.isBetweenValues(
                      AppDateUtils.toIsoDate(month.firstDay),
                      AppDateUtils.toIsoDate(month.lastDay),
                    ) |
                    row.incomePlanId.isIn(planIds),
              )
              ..orderBy([
                (row) => OrderingTerm.desc(row.receivedDate),
                (row) => OrderingTerm.desc(row.id),
              ]))
            .get();
    final receiptsByPlan = <int, List<IncomeReceiptRow>>{};
    for (final receipt in receipts) {
      (receiptsByPlan[receipt.incomePlanId] ??= []).add(receipt);
    }

    final entries = [
      for (final plan in plans)
        (
          plan: plan,
          draft: IncomeDraft(
            title: plan.title,
            kind: IncomeKind.values.byName(plan.kind),
            amount: Money.fromSatang(plan.amountSatang),
            isFamilySupport: plan.isFamilySupport,
            dueDate: plan.dueDate == null
                ? null
                : DateTime.parse(plan.dueDate!),
            eligibleDayTypeIds: plan.allWorkdays
                ? null
                : dayTypesByPlan[plan.id] ?? const {},
          ),
          receipts: receiptsByPlan[plan.id] ?? const <IncomeReceiptRow>[],
        ),
    ];
    MonthlyIncomeTotals calculate(
      Iterable<IncomeEntry> active,
      Iterable<IncomeReceiptRow> actual,
    ) {
      return IncomeCalculator.calculate(
        month: month,
        asOf: _clock.today(),
        dayTypeFor: (date) {
          final type = calendar.typeFor(date);
          return type == null ? null : (id: type.id, isWorkDay: type.isWorkDay);
        },
        dailyRates: active
            .where((entry) => entry.draft.kind == IncomeKind.daily)
            .map(
              (entry) => DailyIncomeRate(
                entry.draft.amount,
                eligibleDayTypeIds: entry.draft.eligibleDayTypeIds,
              ),
            ),
        scheduled: active
            .where((entry) => entry.draft.kind != IncomeKind.daily)
            .map(
              (entry) =>
                  (amount: entry.draft.amount, dueDate: entry.draft.dueDate!),
            ),
        receipts: actual.map(
          (row) => (
            amount: Money.fromSatang(row.amountSatang),
            receivedDate: DateTime.parse(row.receivedDate),
          ),
        ),
      );
    }

    final active = entries.where((entry) => entry.plan.isActive);
    final support = entries.where((entry) => entry.draft.isFamilySupport);
    final supportReceived = support
        .expand((entry) => entry.receipts)
        .where(
          (row) => !DateTime.parse(row.receivedDate).isAfter(_clock.today()),
        )
        .fold(
          const Money.zero(),
          (total, row) => total + Money.fromSatang(row.amountSatang),
        );

    return (
      planId: planId,
      entries: entries,
      dayTypes: calendar.dayTypes,
      totals: calculate(active, receipts),
      supportForecast: calculate(
        active.where((entry) => entry.draft.isFamilySupport),
        [],
      ).forecast,
      supportReceived: supportReceived,
    );
  });

  Future<void> savePlan({
    required int monthlyPlanId,
    required IncomeDraft draft,
    int? id,
  }) async {
    final title = draft.title.trim();
    if (title.isEmpty || title.length > 100) {
      throw const AppException('ระบุชื่อรายรับ 1–100 ตัวอักษร');
    }
    _validateAmount(draft.amount);
    final isDaily = draft.kind == IncomeKind.daily;
    final dayTypes = isDaily ? draft.eligibleDayTypeIds : null;
    if (dayTypes?.isEmpty == true) {
      throw const AppException('เลือกประเภทวันอย่างน้อยหนึ่งประเภท');
    }

    await _database.transaction(() async {
      final monthPlan = await _database.monthlyPlanDao.getById(monthlyPlanId);
      if (monthPlan == null) throw const AppException('ไม่พบแผนรายเดือน');
      final month = YearMonth(year: monthPlan.year, month: monthPlan.month);
      final dueDate = draft.dueDate;
      if ((!isDaily && dueDate == null) ||
          (dueDate != null && !month.contains(dueDate))) {
        throw const AppException('เลือกวันคาดว่าจะรับเงินภายในเดือนของแผน');
      }
      final table = _database.incomePlans;
      final duplicate =
          await (_database.select(table)..where(
                (row) =>
                    row.monthlyPlanId.equals(monthlyPlanId) &
                    row.title.equals(title) &
                    row.kind.equals(draft.kind.name) &
                    row.id.equalsNullable(id).not(),
              ))
              .getSingleOrNull();
      if (duplicate != null) {
        throw const AppException('มีรายรับชื่อนี้และประเภทนี้ในเดือนนี้แล้ว');
      }

      final changes = IncomePlansCompanion.insert(
        monthlyPlanId: monthlyPlanId,
        title: title,
        kind: draft.kind.name,
        amountSatang: draft.amount.satang,
        dueDate: Value(
          dueDate == null ? null : AppDateUtils.toIsoDate(dueDate),
        ),
        allWorkdays: Value(dayTypes == null),
        isFamilySupport: Value(draft.isFamilySupport),
      );
      final int planId;
      if (id == null) {
        planId = await _database.into(table).insert(changes);
      } else {
        final updated =
            await (_database.update(table)..where(
                  (row) =>
                      row.id.equals(id) &
                      row.monthlyPlanId.equals(monthlyPlanId),
                ))
                .write(changes);
        if (updated == 0) throw const AppException('ไม่พบรายการรายรับ');
        planId = id;
      }

      final conditions = _database.incomePlanDayTypes;
      await (_database.delete(
        conditions,
      )..where((row) => row.incomePlanId.equals(planId))).go();
      if (dayTypes != null) {
        await _database.batch((batch) {
          batch.insertAll(
            conditions,
            dayTypes.map(
              (id) => IncomePlanDayTypesCompanion.insert(
                incomePlanId: planId,
                dayTypeId: id,
              ),
            ),
          );
        });
      }
    });
  }

  Future<void> setActive(int id, bool active) async {
    await (_database.update(_database.incomePlans)
          ..where((row) => row.id.equals(id)))
        .write(IncomePlansCompanion(isActive: Value(active)));
  }

  Future<void> deletePlan(int id) => _database.transaction(() async {
    final firstReceipt =
        await (_database.select(_database.incomeReceipts)
              ..where((row) => row.incomePlanId.equals(id))
              ..limit(1))
            .getSingleOrNull();
    if (firstReceipt != null) {
      throw const AppException(
        'รายการนี้มียอดรับจริง กรุณาปิดรายการเพื่อเก็บประวัติ',
      );
    }
    await (_database.delete(
      _database.incomePlans,
    )..where((row) => row.id.equals(id))).go();
  });

  Future<void> saveReceipt({
    required int planId,
    required Money amount,
    required DateTime date,
    int? id,
  }) async {
    _validateAmount(amount);
    final today = AppDateUtils.dateOnly(_clock.today());
    if (date.year < 1 || AppDateUtils.dateOnly(date).isAfter(today)) {
      throw const AppException('วันที่รับเงินจริงต้องไม่เกินวันนี้');
    }

    final table = _database.incomeReceipts;
    final data = IncomeReceiptsCompanion.insert(
      incomePlanId: planId,
      amountSatang: amount.satang,
      receivedDate: AppDateUtils.toIsoDate(date),
    );
    if (id == null) {
      await _database.into(table).insert(data);
      return;
    }
    final changed =
        await (_database.update(table)..where(
              (row) => row.id.equals(id) & row.incomePlanId.equals(planId),
            ))
            .write(data);
    if (changed == 0) throw const AppException('ไม่พบยอดรับจริง');
  }

  Future<void> deleteReceipt(int id) async {
    await (_database.delete(
      _database.incomeReceipts,
    )..where((row) => row.id.equals(id))).go();
  }

  void _validateAmount(Money amount) {
    if (!amount.isPositive || amount.satang > IncomeDraft.maxAmountSatang) {
      throw const AppException(
        'ระบุจำนวนเงินตั้งแต่ 0.01 ถึง 99,999,999.99 บาท',
      );
    }
  }
}
