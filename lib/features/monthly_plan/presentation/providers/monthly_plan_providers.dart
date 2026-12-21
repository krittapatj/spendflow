import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spendflow/core/clock/clock_provider.dart';
import 'package:spendflow/core/database/database_provider.dart';

import '../../data/repositories/drift_monthly_plan_repository.dart';
import '../../domain/entities/monthly_plan.dart';
import '../../domain/repositories/monthly_plan_repository.dart';
import '../../domain/services/monthly_plan_service.dart';

final monthlyPlanRepositoryProvider = Provider<MonthlyPlanRepository>((ref) {
  final database = ref.watch(databaseProvider);
  final clock = ref.watch(appClockProvider);
  return DriftMonthlyPlanRepository(database.monthlyPlanDao, clock);
});

final monthlyPlanServiceProvider = Provider<MonthlyPlanService>((ref) {
  return MonthlyPlanService(ref.watch(monthlyPlanRepositoryProvider));
});

final monthlyPlansProvider = StreamProvider.autoDispose<List<MonthlyPlan>>(
  (ref) => ref.watch(monthlyPlanRepositoryProvider).watchAll(),
);

final monthlyPlanProvider = StreamProvider.autoDispose
    .family<MonthlyPlan?, int>(
      (ref, id) => ref.watch(monthlyPlanRepositoryProvider).watchById(id),
    );
