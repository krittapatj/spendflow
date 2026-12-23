import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spendflow/core/clock/clock_provider.dart';
import 'package:spendflow/core/database/database_provider.dart';
import 'package:spendflow/features/expense/presentation/expense_tracking_providers.dart';
import 'package:spendflow/features/family/data/family_repository.dart';
import 'package:spendflow/features/income/presentation/income_providers.dart';
import 'package:spendflow/shared/domain/value_objects/year_month.dart';

final familyRepositoryProvider = Provider<FamilyRepository>((ref) {
  return FamilyRepository(
    ref.watch(databaseProvider),
    ref.watch(expenseTrackingRepositoryProvider),
    ref.watch(incomeRepositoryProvider),
    ref.watch(appClockProvider),
  );
});

final familyMonthProvider = FutureProvider.autoDispose
    .family<FamilyMonth?, YearMonth>((ref, month) {
      final expenses = ref.watch(expenseLedgerProvider(month).future);
      final income = ref.watch(incomeMonthProvider(month).future);
      final repository = ref.watch(familyRepositoryProvider);
      return (expenses, income).wait.then((_) => repository.load(month));
    });
