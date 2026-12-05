import 'package:flutter_test/flutter_test.dart';

import 'package:spendflow/core/clock/app_clock.dart';

import '../../helpers/fake_app_clock.dart';

void main() {
  group('AppClock', () {
    test('returns current date and time', () {
      final date = DateTime(2026, 12, 5, 20, 40);

      final clock = FakeAppClock(date);

      expect(clock.now(), date);
    });

    test('today removes time information', () {
      final clock = FakeAppClock(DateTime(2026, 12, 5, 20, 40, 30));

      expect(clock.today(), DateTime(2026, 12, 5));
    });

    test('supports simulated date changes', () {
      final clock = FakeAppClock(DateTime(2026, 12, 31, 23, 59));

      clock.currentDateTime = DateTime(2027, 1, 1, 0, 1);

      expect(clock.today(), DateTime(2027, 1, 1));
    });

    test('system clock today has no time component', () {
      const clock = SystemAppClock();

      final today = clock.today();

      expect(today.hour, 0);
      expect(today.minute, 0);
      expect(today.second, 0);
      expect(today.millisecond, 0);
      expect(today.microsecond, 0);
    });
  });
}
