import 'package:flutter_test/flutter_test.dart';

import 'package:spendflow/core/utils/date_utils.dart';
import 'package:spendflow/shared/domain/value_objects/year_month.dart';

void main() {
  group('AppDateUtils', () {
    test('formats Thai month', () {
      final month = YearMonth.parse('2026-12');

      expect(AppDateUtils.formatThaiMonth(month), 'ธันวาคม 2569');
    });

    test('formats Thai date', () {
      expect(
        AppDateUtils.formatThaiDate(DateTime(2026, 12, 5)),
        '5 ธันวาคม 2569',
      );
    });

    test('formats short Thai date', () {
      expect(
        AppDateUtils.formatThaiShortDate(DateTime(2026, 12, 5)),
        '5 ธ.ค. 2569',
      );
    });

    test('formats ISO date', () {
      expect(AppDateUtils.toIsoDate(DateTime(2026, 1, 5)), '2026-01-05');
    });

    test('removes time from date', () {
      expect(
        AppDateUtils.dateOnly(DateTime(2026, 12, 5, 20, 40)),
        DateTime(2026, 12, 5),
      );
    });

    test('compares dates without time', () {
      expect(
        AppDateUtils.isSameDay(
          DateTime(2026, 12, 5, 8),
          DateTime(2026, 12, 5, 20),
        ),
        isTrue,
      );
    });
  });
}
