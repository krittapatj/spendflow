import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spendflow/features/budget/presentation/budget_providers.dart';
import 'package:spendflow/features/family/data/family_repository.dart';
import 'package:spendflow/features/family/presentation/family_providers.dart';
import 'package:spendflow/features/expense/presentation/expense_tracking_providers.dart';
import 'package:spendflow/features/income/presentation/income_providers.dart';
import 'package:spendflow/features/monthly_plan/presentation/providers/monthly_plan_providers.dart';
import 'package:spendflow/shared/domain/value_objects/year_month.dart';

typedef DashboardOverview = ({MonthlyBudget budget, FamilyMonth? family});

final dashboardOverviewProvider = FutureProvider.autoDispose
    .family<DashboardOverview?, YearMonth>((ref, month) async {
      ref.listen(monthlyPlansProvider, (previous, next) {
        if (previous?.hasValue != true || !next.hasValue) return;
        final oldPlan = previous!.value!
            .where((plan) => plan.yearMonth == month)
            .firstOrNull;
        final newPlan = next.value!
            .where((plan) => plan.yearMonth == month)
            .firstOrNull;
        if (oldPlan?.id != newPlan?.id ||
            oldPlan?.familyMode != newPlan?.familyMode ||
            oldPlan?.familyPayerName != newPlan?.familyPayerName) {
          ref.invalidate(incomeMonthProvider(month));
          ref.invalidate(expenseLedgerProvider(month));
        }
      });
      final budgetFuture = ref.watch(monthlyBudgetProvider(month).future);
      final familyFuture = ref.watch(familyMonthProvider(month).future);
      final (budget, family) = await (budgetFuture, familyFuture).wait;
      if (budget.ledger.monthlyPlanId == null) return null;
      return (budget: budget, family: family);
    });
