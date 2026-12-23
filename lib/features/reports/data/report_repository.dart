import 'package:drift/drift.dart';
import 'package:spendflow/core/database/app_database.dart';
import 'package:spendflow/core/utils/date_utils.dart';
import 'package:spendflow/features/budget/domain/budget_calculator.dart';
import 'package:spendflow/features/budget/presentation/budget_providers.dart';
import 'package:spendflow/features/expense/data/expense_tracking_repository.dart';
import 'package:spendflow/features/income/data/income_repository.dart';
import 'package:spendflow/features/income/domain/income_calculator.dart';
import 'package:spendflow/shared/domain/value_objects/year_month.dart';

typedef ReportRange = ({DateTime start, DateTime end});
typedef ReportData = ({
  List<ExpenseLine> lines,
  ExpenseBudget expenses,
  Map<YearMonth, MonthlyIncomeTotals> incomeByMonth,
});

class ReportRepository {
  const ReportRepository(this._database, this._tracking, this._income);

  final AppDatabase _database;
  final ExpenseTrackingRepository _tracking;
  final IncomeRepository _income;

  Future<ReportData> load(ReportRange range) async {
    final start = AppDateUtils.dateOnly(range.start);
    final end = AppDateUtils.dateOnly(range.end);
    if (end.isBefore(start)) throw ArgumentError('Report end precedes start');
    final first = YearMonth.fromDate(start);
    final last = YearMonth.fromDate(end);

    return _database.transaction(() async {
      final plans = await _database.select(_database.monthlyPlans).get();
      final receipts =
          await (_database.selectOnly(_database.incomeReceipts, distinct: true)
                ..addColumns([_database.incomeReceipts.receivedDate])
                ..where(
                  _database.incomeReceipts.receivedDate.isBetweenValues(
                    AppDateUtils.toIsoDate(first.firstDay),
                    AppDateUtils.toIsoDate(last.lastDay),
                  ),
                ))
              .get();

      final months = <YearMonth>{
        for (final plan in plans) YearMonth(year: plan.year, month: plan.month),
        for (final receipt in receipts)
          YearMonth.fromDate(
            DateTime.parse(
              receipt.read(_database.incomeReceipts.receivedDate)!,
            ),
          ),
      }.where((month) => month >= first && month <= last).toList()..sort();

      final lines = <ExpenseLine>[];
      final income = <YearMonth, MonthlyIncomeTotals>{};
      for (final month in months) {
        final ledger = await _tracking.load(month, generateDue: false);
        lines.addAll(
          ledger.lines.where(
            (line) => !line.date.isBefore(start) && !line.date.isAfter(end),
          ),
        );
        income[month] = (await _income.load(month)).totals;
      }
      return (
        lines: List<ExpenseLine>.unmodifiable(lines),
        expenses: summarizeExpenses(lines),
        incomeByMonth: Map<YearMonth, MonthlyIncomeTotals>.unmodifiable(income),
      );
    });
  }
}
