import 'package:spendflow/features/expense/domain/expense_planner.dart';
import 'package:spendflow/shared/domain/value_objects/money.dart';

typedef BudgetLine = ({Money? planned, Money? actual, ExpensePayer payer});

final class ExpenseBudget {
  const ExpenseBudget({
    required this.plannedSelf,
    required this.plannedFamily,
    required this.recorded,
    required this.reserved,
    required this.saved,
    required this.overspent,
    required this.unplanned,
  });

  final Money plannedSelf;
  final Money plannedFamily;
  final Money recorded;
  final Money reserved;
  final Money saved;
  final Money overspent;
  final Money unplanned;

  Money get planned => plannedSelf + plannedFamily;

  Money baseline(Money forecastIncome) => forecastIncome - planned;

  Money freeSpending(Money forecastIncome) =>
      baseline(forecastIncome) + saved - overspent - unplanned;

  static ExpenseBudget calculate(Iterable<BudgetLine> lines) {
    var plannedSelf = const Money.zero();
    var plannedFamily = const Money.zero();
    var recorded = const Money.zero();
    var reserved = const Money.zero();
    var saved = const Money.zero();
    var overspent = const Money.zero();
    var unplanned = const Money.zero();

    for (final line in lines) {
      final planned = line.planned;
      final actual = line.actual;
      if (actual != null) recorded += actual;
      if (planned == null) {
        if (actual != null) unplanned += actual;
        continue;
      }

      switch (line.payer) {
        case ExpensePayer.self:
          plannedSelf += planned;
        case ExpensePayer.family:
          plannedFamily += planned;
      }
      if (actual == null) {
        reserved += planned;
      } else if (actual <= planned) {
        saved += planned - actual;
      } else {
        overspent += actual - planned;
      }
    }
    return ExpenseBudget(
      plannedSelf: plannedSelf,
      plannedFamily: plannedFamily,
      recorded: recorded,
      reserved: reserved,
      saved: saved,
      overspent: overspent,
      unplanned: unplanned,
    );
  }
}
