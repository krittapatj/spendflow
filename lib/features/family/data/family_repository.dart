import 'package:drift/drift.dart';
import 'package:spendflow/core/clock/app_clock.dart';
import 'package:spendflow/core/database/app_database.dart';
import 'package:spendflow/core/errors/app_exception.dart';
import 'package:spendflow/core/utils/date_utils.dart';
import 'package:spendflow/features/expense/data/expense_tracking_repository.dart';
import 'package:spendflow/features/expense/domain/expense_planner.dart';
import 'package:spendflow/features/family/data/family_mode_history.dart';
import 'package:spendflow/features/family/domain/family_calculator.dart';
import 'package:spendflow/features/income/data/income_repository.dart';
import 'package:spendflow/features/monthly_plan/domain/entities/family_mode.dart';
import 'package:spendflow/shared/domain/value_objects/money.dart';
import 'package:spendflow/shared/domain/value_objects/year_month.dart';

typedef FamilyMonth = ({
  MonthlyPlanRow plan,
  FamilyModeHistory history,
  FamilyAmounts forecast,
  FamilyAmounts actual,
  Money paid,
  Money remaining,
  Money excess,
  List<FamilyPaymentRow> payments,
});

class FamilyRepository {
  const FamilyRepository(
    this._database,
    this._expenses,
    this._income,
    this._clock,
  );

  final AppDatabase _database;
  final ExpenseTrackingRepository _expenses;
  final IncomeRepository _income;
  final AppClock _clock;

  Future<FamilyMonth?> load(YearMonth month) => _database.transaction(() async {
    final plan = await _database.monthlyPlanDao.getByMonth(
      month.year,
      month.month,
    );
    if (plan == null) return null;
    final history = await FamilyModeHistory.load(_database, plan);
    final income = await _income.load(month);
    final ledger = await _expenses.load(month);
    final payments =
        await (_database.select(_database.familyPayments)
              ..where((row) => row.monthlyPlanId.equals(plan.id))
              ..orderBy([
                (row) => OrderingTerm.desc(row.date),
                (row) => OrderingTerm.desc(row.id),
              ]))
            .get();

    final today = _clock.today();
    var forecastsOffset = const Money.zero();
    var forecastsRepay = const Money.zero();
    var actualOffset = const Money.zero();
    var actualRepay = const Money.zero();
    var offsetPlanned = false;
    var offsetStarted = false;
    for (var day = 1; day <= month.daysInMonth; day++) {
      final date = DateTime(month.year, month.month, day);
      if (history.modeOn(date) == FamilyMode.offset) {
        offsetPlanned = true;
        if (!date.isAfter(today)) offsetStarted = true;
      }
    }
    for (final line in ledger.lines) {
      final mode = history.modeOn(line.date);
      final planned = line.planned;
      if (planned?.terms.payer == ExpensePayer.family &&
          mode != FamilyMode.selfPaid) {
        if (mode == FamilyMode.offset) {
          forecastsOffset += planned!.terms.amount;
        } else {
          forecastsRepay += planned!.terms.amount;
        }
      }
      final actual = line.actual;
      if (actual != null &&
          line.payer == ExpensePayer.family &&
          !line.date.isAfter(today)) {
        final amount = Money.fromSatang(actual.actualSatang);
        if (mode == FamilyMode.offset) {
          actualOffset += amount;
        } else {
          actualRepay += amount;
        }
      }
    }
    final forecast = FamilyCalculator.calculate(
      expensesToOffset: forecastsOffset,
      expensesToRepay: forecastsRepay,
      support: offsetPlanned ? income.supportForecast : const Money.zero(),
    );
    final actual = FamilyCalculator.calculate(
      expensesToOffset: actualOffset,
      expensesToRepay: actualRepay,
      support: offsetStarted ? income.supportReceived : const Money.zero(),
    );
    final paid = payments.fold(
      const Money.zero(),
      (total, payment) => total + Money.fromSatang(payment.amountSatang),
    );
    return (
      plan: plan,
      history: history,
      forecast: forecast,
      actual: actual,
      paid: paid,
      remaining: FamilyCalculator.positive(actual.due - paid),
      excess: FamilyCalculator.positive(paid - actual.due),
      payments: payments,
    );
  });

  Future<void> setMode(YearMonth month, DateTime date, FamilyMode mode) async {
    if (!month.contains(date)) {
      throw const AppException('เลือกวันที่ในเดือนของแผน');
    }
    await _database.transaction(() async {
      final plan = await _database.monthlyPlanDao.getByMonth(
        month.year,
        month.month,
      );
      if (plan == null) throw const AppException('ไม่พบแผนรายเดือน');
      await _database
          .into(_database.familyModeChanges)
          .insertOnConflictUpdate(
            FamilyModeChangesCompanion.insert(
              monthlyPlanId: plan.id,
              effectiveFrom: AppDateUtils.toIsoDate(date),
              mode: mode.value,
            ),
          );
    });
  }

  Future<void> recordPayment(
    YearMonth month,
    DateTime date,
    Money amount,
    String notes,
  ) async {
    final day = AppDateUtils.dateOnly(date);
    if (day.isBefore(month.firstDay) ||
        day.isAfter(_clock.today()) ||
        !amount.isPositive ||
        notes.trim().length > 500) {
      throw const AppException('ตรวจสอบวันที่ จำนวนเงิน และหมายเหตุ');
    }
    await _database.transaction(() async {
      final data = await load(month);
      if (data == null) throw const AppException('ไม่พบแผนรายเดือน');
      if (amount > data.remaining) {
        throw const AppException('จำนวนเงินเกินยอดที่ยังค้าง');
      }
      await _database
          .into(_database.familyPayments)
          .insert(
            FamilyPaymentsCompanion.insert(
              monthlyPlanId: data.plan.id,
              date: AppDateUtils.toIsoDate(date),
              amountSatang: amount.satang,
              notes: Value(notes.trim().isEmpty ? null : notes.trim()),
            ),
          );
    });
  }
}
