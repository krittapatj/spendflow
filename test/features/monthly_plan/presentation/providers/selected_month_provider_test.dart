import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:spendflow/core/clock/clock_provider.dart';
import 'package:spendflow/features/monthly_plan/presentation/providers/selected_month_provider.dart';
import 'package:spendflow/shared/domain/value_objects/year_month.dart';

import '../../../../helpers/fake_app_clock.dart';

void main() {
  late ProviderContainer container;
  late FakeAppClock clock;

  setUp(() {
    clock = FakeAppClock(DateTime(2026, 12, 5, 20, 40));

    container = ProviderContainer(
      overrides: [appClockProvider.overrideWithValue(clock)],
    );
  });

  tearDown(() {
    container.dispose();
  });

  group('SelectedMonthProvider', () {
    test('initializes with current month', () {
      final month = container.read(selectedMonthProvider);

      expect(month, YearMonth.parse('2026-12'));
    });

    test('selects a specific month', () {
      container
          .read(selectedMonthProvider.notifier)
          .selectMonth(YearMonth.parse('2026-06'));

      expect(container.read(selectedMonthProvider), YearMonth.parse('2026-06'));
    });

    test('selects month from date', () {
      container
          .read(selectedMonthProvider.notifier)
          .selectDate(DateTime(2027, 3, 15));

      expect(container.read(selectedMonthProvider), YearMonth.parse('2027-03'));
    });

    test('moves to previous month', () {
      container.read(selectedMonthProvider.notifier).previousMonth();

      expect(container.read(selectedMonthProvider), YearMonth.parse('2026-11'));
    });

    test('moves to next year', () {
      container.read(selectedMonthProvider.notifier).nextMonth();

      expect(container.read(selectedMonthProvider), YearMonth.parse('2027-01'));
    });

    test('returns to current month', () {
      final notifier = container.read(selectedMonthProvider.notifier);

      notifier.selectMonth(YearMonth.parse('2027-06'));

      notifier.goToCurrentMonth();

      expect(container.read(selectedMonthProvider), YearMonth.parse('2026-12'));
    });

    test('reads updated clock when returning to current month', () {
      final notifier = container.read(selectedMonthProvider.notifier);

      clock.currentDateTime = DateTime(2027, 1, 1);

      notifier.goToCurrentMonth();

      expect(container.read(selectedMonthProvider), YearMonth.parse('2027-01'));
    });

    test('notifies listeners when month changes', () {
      final changes = <YearMonth>[];

      final subscription = container.listen(selectedMonthProvider, (
        previous,
        next,
      ) {
        changes.add(next);
      });

      container.read(selectedMonthProvider.notifier).nextMonth();

      expect(changes, [YearMonth.parse('2027-01')]);

      subscription.close();
    });
  });
}
