import 'package:flutter_test/flutter_test.dart';

import 'package:spendflow/shared/domain/value_objects/year_month.dart';

void main() {
  group('YearMonth', () {
    test('creates a valid year and month', () {
      final value = YearMonth(year: 2026, month: 12);

      expect(value.year, 2026);
      expect(value.month, 12);
    });

    test('creates from DateTime', () {
      final value = YearMonth.fromDate(DateTime(2026, 12, 5));

      expect(value.toIsoString(), '2026-12');
    });

    test('parses ISO year-month', () {
      final value = YearMonth.parse('2026-12');

      expect(value.year, 2026);
      expect(value.month, 12);
    });

    test('rejects invalid month', () {
      expect(() => YearMonth(year: 2026, month: 13), throwsArgumentError);
    });

    test('rejects invalid year', () {
      expect(() => YearMonth(year: 0, month: 1), throwsArgumentError);
    });

    test('rejects invalid ISO format', () {
      expect(() => YearMonth.parse('2026/12'), throwsFormatException);
    });

    test('rejects invalid ISO month', () {
      expect(() => YearMonth.parse('2026-13'), throwsFormatException);
    });

    test('returns first day of month', () {
      final value = YearMonth.parse('2026-12');

      expect(value.firstDay, DateTime(2026, 12, 1));
    });

    test('returns last day of month', () {
      final value = YearMonth.parse('2026-12');

      expect(value.lastDay, DateTime(2026, 12, 31));
    });

    test('handles normal February', () {
      final value = YearMonth.parse('2026-02');

      expect(value.daysInMonth, 28);
    });

    test('handles leap year February', () {
      final value = YearMonth.parse('2028-02');

      expect(value.daysInMonth, 29);
    });

    test('handles months with 30 days', () {
      final value = YearMonth.parse('2026-04');

      expect(value.daysInMonth, 30);
    });

    test('moves to next year correctly', () {
      final value = YearMonth.parse('2026-12');

      expect(value.nextMonth.toIsoString(), '2027-01');
    });

    test('moves to previous year correctly', () {
      final value = YearMonth.parse('2027-01');

      expect(value.previousMonth.toIsoString(), '2026-12');
    });

    test('adds multiple months', () {
      final value = YearMonth.parse('2026-12');

      expect(value.addMonths(3).toIsoString(), '2027-03');
    });

    test('checks whether date belongs to month', () {
      final value = YearMonth.parse('2026-12');

      expect(value.contains(DateTime(2026, 12, 5)), isTrue);

      expect(value.contains(DateTime(2027, 1, 1)), isFalse);
    });

    test('converts to Buddhist year', () {
      final value = YearMonth.parse('2026-12');

      expect(value.buddhistYear, 2569);
    });

    test('supports value equality', () {
      expect(YearMonth.parse('2026-12'), YearMonth(year: 2026, month: 12));
    });

    test('compares year and month correctly', () {
      expect(YearMonth.parse('2027-01') > YearMonth.parse('2026-12'), isTrue);
    });

    test('rejects month beyond supported year range', () {
      final value = YearMonth.parse('9999-12');

      expect(() => value.nextMonth, throwsArgumentError);
    });
  });
}
