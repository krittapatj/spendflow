final class Money implements Comparable<Money> {
  final int satang;

  const Money.fromSatang(this.satang);

  const Money.zero() : satang = 0;

  factory Money.fromBaht(int baht) {
    return Money.fromSatang(baht * 100);
  }

  factory Money.parse(String value) {
    final input = value.trim();

    final pattern = RegExp(r'^-?\d+(\.\d{1,2})?$');

    if (!pattern.hasMatch(input)) {
      throw FormatException('Invalid money amount', value);
    }

    final isNegative = input.startsWith('-');

    final unsignedValue = isNegative ? input.substring(1) : input;

    final parts = unsignedValue.split('.');

    final wholeBaht = int.parse(parts[0]);

    final decimalSatang = parts.length == 2
        ? int.parse(parts[1].padRight(2, '0'))
        : 0;

    final totalSatang = (wholeBaht * 100) + decimalSatang;

    return Money.fromSatang(isNegative ? -totalSatang : totalSatang);
  }

  bool get isZero => satang == 0;

  bool get isPositive => satang > 0;

  bool get isNegative => satang < 0;

  Money operator +(Money other) {
    return Money.fromSatang(satang + other.satang);
  }

  Money operator -(Money other) {
    return Money.fromSatang(satang - other.satang);
  }

  Money operator *(int multiplier) {
    return Money.fromSatang(satang * multiplier);
  }

  Money operator -() {
    return Money.fromSatang(-satang);
  }

  @override
  int compareTo(Money other) {
    return satang.compareTo(other.satang);
  }

  bool operator >(Money other) => satang > other.satang;

  bool operator <(Money other) => satang < other.satang;

  bool operator >=(Money other) => satang >= other.satang;

  bool operator <=(Money other) => satang <= other.satang;

  String toDecimalString() {
    final absolute = satang.abs();

    final baht = absolute ~/ 100;

    final decimal = (absolute % 100).toString().padLeft(2, '0');

    final sign = isNegative ? '-' : '';

    return '$sign$baht.$decimal';
  }

  @override
  String toString() => toDecimalString();

  @override
  bool operator ==(Object other) {
    return identical(this, other) || other is Money && other.satang == satang;
  }

  @override
  int get hashCode => satang.hashCode;
}
