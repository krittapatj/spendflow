abstract interface class AppClock {
  DateTime now();

  DateTime today();
}

final class SystemAppClock implements AppClock {
  const SystemAppClock();

  @override
  DateTime now() {
    return DateTime.now();
  }

  @override
  DateTime today() {
    final current = now();

    return DateTime(current.year, current.month, current.day);
  }
}
