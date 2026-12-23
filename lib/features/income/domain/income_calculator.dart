import 'package:spendflow/core/utils/date_utils.dart';
import 'package:spendflow/shared/domain/value_objects/money.dart';
import 'package:spendflow/shared/domain/value_objects/year_month.dart';

typedef IncomeDayType = ({int id, bool isWorkDay});

final class DailyIncomeRate {
  final Money amountPerDay;

  /// An omitted selection uses the calendar's workday flag.
  final Set<int>? eligibleDayTypeIds;

  const DailyIncomeRate(this.amountPerDay, {this.eligibleDayTypeIds});

  bool appliesTo(IncomeDayType dayType) =>
      eligibleDayTypeIds?.contains(dayType.id) ?? dayType.isWorkDay;
}

typedef ScheduledIncome = ({Money amount, DateTime dueDate});
typedef IncomeReceipt = ({Money amount, DateTime receivedDate});

typedef MonthlyIncomeTotals = ({Money forecast, Money accrued, Money received});

abstract final class IncomeCalculator {
  static MonthlyIncomeTotals calculate({
    required YearMonth month,
    required DateTime asOf,
    required IncomeDayType? Function(DateTime date) dayTypeFor,
    Iterable<DailyIncomeRate> dailyRates = const [],
    Iterable<ScheduledIncome> scheduled = const [],
    Iterable<IncomeReceipt> receipts = const [],
  }) {
    final today = AppDateUtils.dateOnly(asOf);
    var forecast = const Money.zero();
    var accrued = const Money.zero();
    var received = const Money.zero();

    for (var day = 1; day <= month.daysInMonth; day++) {
      final date = DateTime(month.year, month.month, day);
      final dayType = dayTypeFor(date);
      if (dayType == null) continue;

      for (final rate in dailyRates) {
        if (!rate.appliesTo(dayType)) continue;
        forecast += rate.amountPerDay;
        if (date.isBefore(today)) accrued += rate.amountPerDay;
      }
    }

    for (final income in scheduled) {
      final dueDate = AppDateUtils.dateOnly(income.dueDate);
      if (!month.contains(dueDate)) continue;

      forecast += income.amount;
      if (!dueDate.isAfter(today)) accrued += income.amount;
    }

    for (final receipt in receipts) {
      final receivedDate = AppDateUtils.dateOnly(receipt.receivedDate);
      if (month.contains(receivedDate) && !receivedDate.isAfter(today)) {
        received += receipt.amount;
      }
    }

    return (forecast: forecast, accrued: accrued, received: received);
  }
}
