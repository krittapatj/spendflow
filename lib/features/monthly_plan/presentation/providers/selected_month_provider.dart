import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:spendflow/core/clock/clock_provider.dart';
import 'package:spendflow/shared/domain/value_objects/year_month.dart';

final selectedMonthProvider =
    NotifierProvider<SelectedMonthNotifier, YearMonth>(
      SelectedMonthNotifier.new,
    );

class SelectedMonthNotifier extends Notifier<YearMonth> {
  @override
  YearMonth build() {
    final clock = ref.watch(appClockProvider);

    return YearMonth.fromDate(clock.today());
  }

  void selectMonth(YearMonth month) {
    state = month;
  }

  void selectDate(DateTime date) {
    state = YearMonth.fromDate(date);
  }

  void previousMonth() {
    state = state.previousMonth;
  }

  void nextMonth() {
    state = state.nextMonth;
  }

  void goToCurrentMonth() {
    final clock = ref.read(appClockProvider);

    state = YearMonth.fromDate(clock.today());
  }
}
