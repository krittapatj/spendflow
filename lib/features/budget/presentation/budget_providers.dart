import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spendflow/core/utils/date_utils.dart';
import 'package:spendflow/features/budget/domain/budget_calculator.dart';
import 'package:spendflow/features/expense/data/expense_tracking_repository.dart';
import 'package:spendflow/features/expense/presentation/expense_tracking_providers.dart';
import 'package:spendflow/features/income/data/income_repository.dart';
import 'package:spendflow/features/income/presentation/income_providers.dart';
import 'package:spendflow/shared/domain/value_objects/money.dart';
import 'package:spendflow/shared/domain/value_objects/year_month.dart';

typedef MonthlyBudget = ({
  IncomeMonth income,
  ExpenseLedger ledger,
  ExpenseBudget expenses,
});

final monthlyBudgetProvider = FutureProvider.autoDispose
    .family<MonthlyBudget, YearMonth>((ref, month) async {
      final income = ref.watch(incomeMonthProvider(month).future);
      final ledger = ref.watch(expenseLedgerProvider(month).future);
      final values = await (income, ledger).wait;
      return (
        income: values.$1,
        ledger: values.$2,
        expenses: summarizeExpenses(values.$2.lines),
      );
    });

ExpenseBudget summarizeExpenses(Iterable<ExpenseLine> lines, {DateTime? date}) {
  return ExpenseBudget.calculate(
    lines
        .where(
          (line) => date == null || AppDateUtils.isSameDay(date, line.date),
        )
        .map(
          (line) => (
            planned: line.planned?.terms.amount,
            actual: line.actual == null
                ? null
                : Money.fromSatang(line.actual!.actualSatang),
            payer: line.payer,
          ),
        ),
  );
}
