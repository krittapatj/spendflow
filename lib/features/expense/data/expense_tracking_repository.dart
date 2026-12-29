import 'package:drift/drift.dart';
import 'package:spendflow/core/clock/app_clock.dart';
import 'package:spendflow/core/database/app_database.dart';
import 'package:spendflow/core/errors/app_exception.dart';
import 'package:spendflow/core/utils/date_utils.dart';
import 'package:spendflow/features/expense/data/expense_plan_repository.dart';
import 'package:spendflow/features/expense/domain/expense_planner.dart';
import 'package:spendflow/features/family/data/family_mode_history.dart';
import 'package:spendflow/features/monthly_plan/domain/entities/family_mode.dart';
import 'package:spendflow/shared/domain/value_objects/money.dart';
import 'package:spendflow/shared/domain/value_objects/year_month.dart';

typedef ExpenseLine = ({
  int? planId,
  DateTime date,
  String name,
  String category,
  ExpensePayer payer,
  PlannedExpense? planned,
  ExpenseRecordRow? actual,
});

typedef ExpenseLedger = ({
  int? monthlyPlanId,
  FamilyModeHistory? familyHistory,
  List<ExpenseLine> lines,
  List<String> categories,
});

class ExpenseTrackingRepository {
  const ExpenseTrackingRepository(this._database, this._plans, this._clock);

  final AppDatabase _database;
  final ExpensePlanRepository _plans;
  final AppClock _clock;

  Future<ExpenseLedger> load(YearMonth month, {bool generateDue = true}) =>
      _database.transaction(() async {
        final plan = await _plans.load(month);
        final monthlyPlanId = plan.planId;
        if (monthlyPlanId == null) {
          return (
            monthlyPlanId: null,
            familyHistory: null,
            lines: <ExpenseLine>[],
            categories: plan.categories,
          );
        }
        final (:history, :projected) = await _project(
          plan,
          monthlyPlanId,
          generateDue: generateDue,
        );
        final table = _database.expenseRecords;

        final records = await (_database.select(
          table,
        )..where((row) => row.monthlyPlanId.equals(monthlyPlanId))).get();
        final lines = <ExpenseLine>[];
        for (final record in records) {
          final planId = record.expensePlanId;
          final expected = planId == null
              ? null
              : projected.remove((planId, record.date));
          lines.add((
            planId: planId,
            date: DateTime.parse(record.date),
            name: record.name,
            category: record.category,
            payer: ExpensePayer.values.byName(record.payer),
            planned: expected?.planned,
            actual: record,
          ));
        }
        lines.addAll(projected.values);
        lines.sort((a, b) {
          final order = a.date.compareTo(b.date);
          return order != 0 ? order : a.name.compareTo(b.name);
        });
        return (
          monthlyPlanId: monthlyPlanId,
          familyHistory: history,
          lines: lines,
          categories: plan.categories,
        );
      });

  Future<
    ({FamilyModeHistory? history, Map<(int, String), ExpenseLine> projected})
  >
  _project(
    ExpenseMonth plan,
    int monthlyPlanId, {
    required bool generateDue,
  }) async {
    final currentPlan = await _database.monthlyPlanDao.getById(monthlyPlanId);
    final history = currentPlan == null
        ? null
        : await FamilyModeHistory.load(_database, currentPlan);
    final today = _clock.today();
    final projected = <(int, String), ExpenseLine>{};
    for (final entry in plan.entries) {
      for (final expense in entry.occurrences) {
        final selfPaid = history?.modeOn(expense.date) == FamilyMode.selfPaid;
        final payer = selfPaid ? ExpensePayer.self : expense.terms.payer;
        final date = AppDateUtils.toIsoDate(expense.date);
        projected[(entry.plan.id, date)] = (
          planId: entry.plan.id,
          date: expense.date,
          name: entry.plan.name,
          category: entry.category,
          payer: payer,
          planned: expense,
          actual: null,
        );
      }
    }

    final table = _database.expenseRecords;
    if (generateDue) {
      final automatic = projected.values.where(
        (line) =>
            !line.date.isAfter(today) &&
            (line.planned!.kind == ExpenseKind.fixed ||
                line.payer == ExpensePayer.family),
      );
      await _database.batch((batch) {
        batch.insertAll(
          table,
          automatic.map(
            (line) => ExpenseRecordsCompanion.insert(
              monthlyPlanId: monthlyPlanId,
              expensePlanId: Value(line.planId),
              date: AppDateUtils.toIsoDate(line.date),
              name: line.name,
              category: line.category,
              actualSatang: line.planned!.terms.amount.satang,
              payer: line.payer.name,
              isAutomatic: const Value(true),
            ),
          ),
          mode: InsertMode.insertOrIgnore,
        );
      });
    }
    return (history: history, projected: projected);
  }

  Future<void> synchronize() async {
    final currentMonth = YearMonth.fromDate(_clock.today());
    // Unplanned expenses cannot produce automatic entries.
    final plans = _database.expensePlans;
    final months = _database.monthlyPlans;
    final query = _database.select(months, distinct: true).join([
      innerJoin(
        plans,
        plans.monthlyPlanId.equalsExp(months.id),
        useColumns: false,
      ),
    ]);
    for (final row in await query.get()) {
      final plan = row.readTable(months);
      final month = YearMonth(year: plan.year, month: plan.month);
      if (month > currentMonth) continue;
      await _database.transaction(() async {
        final expenses = await _plans.load(month);
        if (expenses.planId != plan.id) return;
        // No need to fetch or sort historical records just to generate due items.
        await _project(expenses, plan.id, generateDue: true);
      });
    }
  }

  Future<void> save({
    required DateTime date,
    required Money amount,
    required String name,
    required String category,
    required ExpensePayer payer,
    required String notes,
    int? planId,
    int? recordId,
  }) async {
    final day = AppDateUtils.dateOnly(date);
    if (day.isAfter(_clock.today())) {
      throw const AppException('บันทึกยอดจริงได้ถึงวันนี้');
    }
    if (amount.isNegative || amount.satang > 9999999999) {
      throw const AppException('ระบุจำนวนเงิน 0–99,999,999.99 บาท');
    }
    final title = name.trim();
    final group = category.trim();
    final memo = notes.trim();
    if (title.isEmpty ||
        title.length > 100 ||
        group.isEmpty ||
        group.length > 100 ||
        memo.length > 500) {
      throw const AppException('ตรวจสอบชื่อ หมวดหมู่ และหมายเหตุ');
    }
    await _database.transaction(() async {
      final month = YearMonth.fromDate(day);
      final ledger = await load(month);
      final monthlyId = ledger.monthlyPlanId;
      if (monthlyId == null) throw const AppException('ไม่พบแผนรายเดือน');
      final iso = AppDateUtils.toIsoDate(day);
      final table = _database.expenseRecords;
      if (payer == ExpensePayer.family &&
          ledger.familyHistory?.modeOn(day) == FamilyMode.selfPaid &&
          (recordId != null || planId == null)) {
        final wasFamily =
            recordId != null &&
            ledger.lines.any(
              (line) =>
                  line.actual?.id == recordId &&
                  line.payer == ExpensePayer.family,
            );
        if (!wasFamily) {
          throw const AppException(
            'วันที่เลือกใช้โหมดจ่ายด้วยตัวเอง กรุณาเลือกจ่ายเอง',
          );
        }
      }
      if (recordId != null) {
        final changed =
            await (_database.update(table)..where(
                  (row) =>
                      row.id.equals(recordId) &
                      row.monthlyPlanId.equals(monthlyId) &
                      row.date.equals(iso),
                ))
                .write(
                  ExpenseRecordsCompanion(
                    actualSatang: Value(amount.satang),
                    notes: Value(memo.isEmpty ? null : memo),
                    name: Value(title),
                    category: Value(group),
                    payer: Value(payer.name),
                  ),
                );
        if (changed == 0) throw const AppException('ไม่พบยอดรายจ่าย');
        return;
      }

      final expected = planId == null
          ? null
          : ledger.lines
                .where(
                  (line) =>
                      line.planId == planId &&
                      line.date == day &&
                      line.planned != null,
                )
                .firstOrNull;
      if (planId != null && expected == null) {
        throw const AppException('รายการตามแผนเปลี่ยนไป กรุณาเปิดใหม่');
      }
      final data = ExpenseRecordsCompanion.insert(
        monthlyPlanId: monthlyId,
        expensePlanId: Value(planId),
        date: iso,
        name: expected?.name ?? title,
        category: expected?.category ?? group,
        actualSatang: amount.satang,
        payer: (expected?.payer ?? payer).name,
        notes: Value(memo.isEmpty ? null : memo),
      );
      await _database
          .into(table)
          .insert(
            data,
            onConflict: DoUpdate(
              (_) => ExpenseRecordsCompanion(
                actualSatang: Value(amount.satang),
                notes: Value(memo.isEmpty ? null : memo),
              ),
              target: [table.expensePlanId, table.date],
            ),
          );
    });
  }

  Future<void> deleteUnplanned(int id) async {
    final deleted = await (_database.delete(
      _database.expenseRecords,
    )..where((row) => row.id.equals(id) & row.expensePlanId.isNull())).go();
    if (deleted == 0) throw const AppException('ลบได้เฉพาะรายการนอกแผน');
  }
}
