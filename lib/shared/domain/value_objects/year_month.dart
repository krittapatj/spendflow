final class YearMonth implements Comparable<YearMonth> {
  final int year;
  final int month;

  YearMonth({required this.year, required this.month}) {
    if (year < 1 || year > 9999) {
      throw ArgumentError.value(
        year,
        'year',
        'Year must be between 1 and 9999',
      );
    }

    if (month < 1 || month > 12) {
      throw ArgumentError.value(
        month,
        'month',
        'Month must be between 1 and 12',
      );
    }
  }

  factory YearMonth.fromDate(DateTime date) {
    return YearMonth(year: date.year, month: date.month);
  }

  factory YearMonth.parse(String value) {
    final pattern = RegExp(r'^\d{4}-\d{2}$');

    if (!pattern.hasMatch(value)) {
      throw FormatException('Invalid year-month format', value);
    }

    final parts = value.split('-');

    final year = int.parse(parts[0]);
    final month = int.parse(parts[1]);

    if (year < 1 || month < 1 || month > 12) {
      throw FormatException('Invalid year-month value', value);
    }

    return YearMonth(year: year, month: month);
  }

  DateTime get firstDay {
    return DateTime(year, month, 1);
  }

  DateTime get lastDay {
    return DateTime(year, month + 1, 0);
  }

  int get daysInMonth => lastDay.day;

  int get buddhistYear => year + 543;

  YearMonth addMonths(int amount) {
    final date = DateTime(year, month + amount, 1);

    return YearMonth.fromDate(date);
  }

  YearMonth get previousMonth => addMonths(-1);

  YearMonth get nextMonth => addMonths(1);

  bool contains(DateTime date) {
    return date.year == year && date.month == month;
  }

  String toIsoString() {
    final formattedYear = year.toString().padLeft(4, '0');

    final formattedMonth = month.toString().padLeft(2, '0');

    return '$formattedYear-$formattedMonth';
  }

  @override
  int compareTo(YearMonth other) {
    final yearComparison = year.compareTo(other.year);

    if (yearComparison != 0) {
      return yearComparison;
    }

    return month.compareTo(other.month);
  }

  bool operator >(YearMonth other) {
    return compareTo(other) > 0;
  }

  bool operator <(YearMonth other) {
    return compareTo(other) < 0;
  }

  bool operator >=(YearMonth other) {
    return compareTo(other) >= 0;
  }

  bool operator <=(YearMonth other) {
    return compareTo(other) <= 0;
  }

  @override
  String toString() => toIsoString();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is YearMonth && other.year == year && other.month == month;
  }

  @override
  int get hashCode => Object.hash(year, month);
}
