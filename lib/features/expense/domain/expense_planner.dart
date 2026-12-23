import 'package:spendflow/core/utils/date_utils.dart';
import 'package:spendflow/shared/domain/value_objects/money.dart';
import 'package:spendflow/shared/domain/value_objects/year_month.dart';

enum ExpenseKind { fixed, budget, oneTime }

enum ExpensePayer { self, family }

typedef ExpenseTerms = ({Money amount, ExpensePayer payer});
typedef PlannedExpense = ({
  DateTime date,
  ExpenseKind kind,
  ExpenseTerms terms,
});

final class ExpenseRule {
  ExpenseRule({
    required this.kind,
    required DateTime startsOn,
    DateTime? endsOn,
    this.defaultTerms,
    Map<int, ExpenseTerms> termsByDayType = const {},
    Set<int>? weekdays,
  }) : startsOn = AppDateUtils.dateOnly(startsOn),
       endsOn = endsOn == null ? null : AppDateUtils.dateOnly(endsOn),
       termsByDayType = Map.unmodifiable(termsByDayType),
       weekdays = weekdays == null ? null : Set.unmodifiable(weekdays) {
    final end = this.endsOn;
    if (end != null && end.isBefore(this.startsOn)) {
      throw ArgumentError.value(end, 'endsOn', 'Must be on or after startsOn');
    }
    if (kind == ExpenseKind.oneTime && end != this.startsOn) {
      throw ArgumentError('A one-time expense must have a single date');
    }
    if (weekdays != null &&
        (weekdays.isEmpty ||
            weekdays.any(
              (day) => day < DateTime.monday || day > DateTime.sunday,
            ))) {
      throw ArgumentError.value(weekdays, 'weekdays', 'Select valid weekdays');
    }
    final terms = [?defaultTerms, ...termsByDayType.values];
    if (terms.isEmpty || terms.any((term) => !term.amount.isPositive)) {
      throw ArgumentError('At least one positive planned amount is required');
    }
  }

  final ExpenseKind kind;
  final DateTime startsOn;
  final DateTime? endsOn;
  final ExpenseTerms? defaultTerms;
  final Map<int, ExpenseTerms> termsByDayType;
  final Set<int>? weekdays;

  bool appliesOn(DateTime date) {
    final end = endsOn;
    return !date.isBefore(startsOn) &&
        (end == null || !date.isAfter(end)) &&
        (weekdays?.contains(date.weekday) ?? true);
  }

  ExpenseTerms? termsFor(int? dayTypeId) =>
      termsByDayType[dayTypeId] ?? defaultTerms;
}

final class ExpensePlanVersion {
  ExpensePlanVersion({required DateTime effectiveFrom, required this.rule})
    : effectiveFrom = AppDateUtils.dateOnly(effectiveFrom);

  final DateTime effectiveFrom;

  /// A version with no rule closes the plan from the effective date onward.
  final ExpenseRule? rule;
}

abstract final class ExpensePlanner {
  /// Projects one plan's occurrences for the month without changing any records.
  static List<PlannedExpense> project({
    required YearMonth month,
    required Iterable<ExpensePlanVersion> versions,
    required int? Function(DateTime date) dayTypeFor,
  }) {
    final ordered = versions.toList()
      ..sort((a, b) => a.effectiveFrom.compareTo(b.effectiveFrom));
    for (var index = 1; index < ordered.length; index++) {
      if (ordered[index - 1].effectiveFrom == ordered[index].effectiveFrom) {
        throw ArgumentError('Plan versions must have distinct effective dates');
      }
    }

    final expenses = <PlannedExpense>[];
    ExpenseRule? active;
    var nextVersion = 0;
    for (var day = 1; day <= month.daysInMonth; day++) {
      final date = DateTime(month.year, month.month, day);
      while (nextVersion < ordered.length &&
          !ordered[nextVersion].effectiveFrom.isAfter(date)) {
        active = ordered[nextVersion++].rule;
      }
      final rule = active;
      if (rule == null || !rule.appliesOn(date)) continue;

      final terms = rule.termsFor(dayTypeFor(date));
      if (terms != null) {
        expenses.add((date: date, kind: rule.kind, terms: terms));
      }
    }
    return List.unmodifiable(expenses);
  }
}
