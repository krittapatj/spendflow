import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spendflow/core/database/database_provider.dart';
import 'package:spendflow/features/calendar/data/calendar_repository.dart';
import 'package:spendflow/shared/domain/value_objects/year_month.dart';

final calendarRepositoryProvider = Provider<CalendarRepository>((ref) {
  return CalendarRepository(ref.watch(databaseProvider));
});

final calendarMonthProvider = FutureProvider.autoDispose
    .family<CalendarMonth, YearMonth>((ref, month) {
      return ref.watch(calendarRepositoryProvider).load(month);
    });
