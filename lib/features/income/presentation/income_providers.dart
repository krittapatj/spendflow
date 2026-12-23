import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spendflow/core/clock/clock_provider.dart';
import 'package:spendflow/core/database/database_provider.dart';
import 'package:spendflow/features/calendar/presentation/calendar_providers.dart';
import 'package:spendflow/features/income/data/income_repository.dart';
import 'package:spendflow/shared/domain/value_objects/year_month.dart';

final incomeRepositoryProvider = Provider<IncomeRepository>((ref) {
  return IncomeRepository(
    ref.watch(databaseProvider),
    ref.watch(calendarRepositoryProvider),
    ref.watch(appClockProvider),
  );
});

final incomeMonthProvider = FutureProvider.autoDispose
    .family<IncomeMonth, YearMonth>(
      (ref, month) => ref.watch(incomeRepositoryProvider).load(month),
    );
