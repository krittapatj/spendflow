import 'package:flutter_test/flutter_test.dart';
import 'package:spendflow/core/utils/money_formatter.dart';
import 'package:spendflow/shared/domain/value_objects/money.dart';

void main() {
  group('MoneyFormatter', () {
    test('formats money with currency symbol', () {
      expect(MoneyFormatter.format(Money.fromBaht(9250)), '฿9,250.00');
    });

    test('formats decimal money', () {
      expect(MoneyFormatter.format(Money.fromSatang(7050)), '฿70.50');
    });

    test('formats negative money', () {
      expect(MoneyFormatter.format(Money.fromBaht(-350)), '-฿350.00');
    });

    test('formats zero money', () {
      expect(MoneyFormatter.format(const Money.zero()), '฿0.00');
    });

    test('formats money without currency symbol', () {
      expect(
        MoneyFormatter.format(Money.fromBaht(9250), showSymbol: false),
        '9,250.00',
      );
    });
  });
}
