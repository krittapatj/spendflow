import 'package:spendflow/core/clock/app_clock.dart';

final class FakeAppClock implements AppClock {
  DateTime currentDateTime;

  FakeAppClock(this.currentDateTime);

  @override
  DateTime now() => currentDateTime;

  @override
  DateTime today() {
    return DateTime(
      currentDateTime.year,
      currentDateTime.month,
      currentDateTime.day,
    );
  }
}
