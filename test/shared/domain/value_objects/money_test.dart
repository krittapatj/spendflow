import 'package:flutter_test/flutter_test.dart';
import 'package:spendflow/shared/domain/value_objects/money.dart';

void main() {
  group('Money', () {
    test('creates money from satang', () {
      final money = Money.fromSatang(7050);

      expect(money.satang, 7050);
    });

    test('creates money from whole baht', () {
      final money = Money.fromBaht(250);

      expect(money.satang, 25000);
    });

    test('parses decimal money accurately', () {
      final money = Money.parse('70.50');

      expect(money.satang, 7050);
    });

    test('parses one decimal place', () {
      expect(Money.parse('70.5').satang, 7050);
    });

    test('parses negative money', () {
      expect(Money.parse('-150.25').satang, -15025);
    });

    test('adds money accurately', () {
      final result = Money.parse('0.10') + Money.parse('0.20');

      expect(result.satang, 30);
    });

    test('subtracts money', () {
      final result = Money.fromBaht(250) - Money.fromBaht(70);

      expect(result.satang, 18000);
    });

    test('multiplies money by working days', () {
      final result = Money.fromBaht(250) * 21;

      expect(result.satang, 525000);
    });

    test('supports negative results', () {
      final result = Money.fromBaht(100) - Money.fromBaht(150);

      expect(result.satang, -5000);
      expect(result.isNegative, isTrue);
    });

    test('supports zero amount', () {
      const money = Money.zero();

      expect(money.isZero, isTrue);
    });

    test('formats decimal string', () {
      expect(Money.fromSatang(7050).toDecimalString(), '70.50');
    });

    test('formats negative decimal string', () {
      expect(Money.fromSatang(-3500).toDecimalString(), '-35.00');
    });

    test('rejects more than two decimal places', () {
      expect(() => Money.parse('10.123'), throwsFormatException);
    });

    test('rejects invalid text', () {
      expect(() => Money.parse('abc'), throwsFormatException);
    });

    test('compares money values', () {
      expect(Money.fromBaht(100) > Money.fromBaht(50), isTrue);
    });

    test('supports value equality', () {
      expect(Money.fromBaht(100), Money.fromSatang(10000));
    });

    test('calculates monthly planned remaining money', () {
      final workIncome = Money.fromBaht(250) * 21;

      final familySupport = Money.fromBaht(4000);

      final plannedExpense = Money.fromBaht(9000);

      final result = workIncome + familySupport - plannedExpense;

      expect(result.satang, 25000);
    });
  });
}
