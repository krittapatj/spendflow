import 'package:spendflow/shared/domain/value_objects/money.dart';

typedef FamilyAmounts = ({Money gross, Money due, Money unusedSupport});

abstract final class FamilyCalculator {
  static FamilyAmounts calculate({
    required Money expensesToOffset,
    required Money expensesToRepay,
    required Money support,
  }) {
    final difference = expensesToOffset - support;
    return (
      gross: expensesToOffset + expensesToRepay,
      due: expensesToRepay + positive(difference),
      unusedSupport: positive(-difference),
    );
  }

  static Money positive(Money amount) =>
      amount.isPositive ? amount : const Money.zero();
}
