import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spendflow/core/clock/clock_provider.dart';
import 'package:spendflow/core/database/database_provider.dart';
import 'package:spendflow/features/expense/data/expense_tracking_repository.dart';
import 'package:spendflow/features/expense/presentation/expense_plan_providers.dart';
import 'package:spendflow/shared/domain/value_objects/year_month.dart';

final expenseTrackingRepositoryProvider = Provider<ExpenseTrackingRepository>((
  ref,
) {
  return ExpenseTrackingRepository(
    ref.watch(databaseProvider),
    ref.watch(expensePlanRepositoryProvider),
    ref.watch(appClockProvider),
  );
});

final expenseLedgerProvider = FutureProvider.autoDispose
    .family<ExpenseLedger, YearMonth>(
      (ref, month) => ref.watch(expenseTrackingRepositoryProvider).load(month),
    );
