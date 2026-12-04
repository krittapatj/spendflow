import 'package:intl/intl.dart';
import 'package:spendflow/shared/domain/value_objects/money.dart';

abstract final class MoneyFormatter {
  static final NumberFormat _integerFormatter = NumberFormat.decimalPattern(
    'en_US',
  );

  static String format(Money money, {bool showSymbol = true}) {
    final absolute = money.satang.abs();

    final baht = absolute ~/ 100;

    final satang = (absolute % 100).toString().padLeft(2, '0');

    final formattedBaht = _integerFormatter.format(baht);

    final sign = money.isNegative ? '-' : '';

    final symbol = showSymbol ? '฿' : '';

    return '$sign$symbol$formattedBaht.$satang';
  }
}
