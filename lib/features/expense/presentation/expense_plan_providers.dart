import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spendflow/core/database/database_provider.dart';
import 'package:spendflow/features/calendar/presentation/calendar_providers.dart';
import 'package:spendflow/features/expense/data/expense_plan_repository.dart';
import 'package:spendflow/shared/domain/value_objects/year_month.dart';

final expensePlanRepositoryProvider = Provider<ExpensePlanRepository>((ref) {
  return ExpensePlanRepository(
    ref.watch(databaseProvider),
    ref.watch(calendarRepositoryProvider),
  );
});

final expenseMonthProvider = FutureProvider.autoDispose
    .family<ExpenseMonth, YearMonth>(
      (ref, month) => ref.watch(expensePlanRepositoryProvider).load(month),
    );
