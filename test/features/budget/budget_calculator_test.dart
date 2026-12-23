import 'package:flutter_test/flutter_test.dart';
import 'package:spendflow/features/budget/domain/budget_calculator.dart';
import 'package:spendflow/features/expense/domain/expense_planner.dart';
import 'package:spendflow/shared/domain/value_objects/money.dart';

void main() {
  test('keeps pending amounts reserved and separates savings, overspend and unplanned expense', () {
    final budget = ExpenseBudget.calculate([
      (planned: Money.fromBaht(100), actual: null, payer: ExpensePayer.self),
      (
        planned: Money.fromBaht(100),
        actual: const Money.zero(),
        payer: ExpensePayer.self,
      ),
      (
        planned: Money.fromBaht(100),
        actual: Money.fromBaht(125),
        payer: ExpensePayer.family,
      ),
      (planned: null, actual: Money.fromBaht(30), payer: ExpensePayer.self),
    ]);
    expect(budget.plannedSelf, Money.fromBaht(200));
    expect(budget.plannedFamily, Money.fromBaht(100));
    expect(budget.reserved, Money.fromBaht(100));
    expect(budget.saved, Money.fromBaht(100));
    expect(budget.overspent, Money.fromBaht(25));
    expect(budget.unplanned, Money.fromBaht(30));
    expect(budget.recorded, Money.fromBaht(155));
    expect(budget.freeSpending(Money.fromBaht(200)), Money.fromBaht(-55));
  });
}
