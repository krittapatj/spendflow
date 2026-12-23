import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:spendflow/app/router/app_routes.dart';
import 'package:spendflow/core/clock/clock_provider.dart';
import 'package:spendflow/core/constants/app_constants.dart';
import 'package:spendflow/core/utils/date_utils.dart';
import 'package:spendflow/core/utils/money_formatter.dart';
import 'package:spendflow/features/budget/presentation/budget_providers.dart';
import 'package:spendflow/features/dashboard/presentation/providers/dashboard_overview_provider.dart';
import 'package:spendflow/features/monthly_plan/presentation/providers/selected_month_provider.dart';
import 'package:spendflow/shared/domain/value_objects/money.dart';
import 'package:spendflow/shared/domain/value_objects/year_month.dart';
import 'package:spendflow/shared/widgets/empty_state.dart';
import 'package:spendflow/shared/widgets/error_state.dart';
import 'package:spendflow/shared/widgets/loading_indicator.dart';
import 'package:spendflow/shared/widgets/month_selector.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month = ref.watch(selectedMonthProvider);
    final notifier = ref.read(selectedMonthProvider.notifier);
    final overview = ref.watch(dashboardOverviewProvider(month));
    final today = ref.watch(appClockProvider).today();

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.appName),
        actions: [
          TextButton(
            key: const Key('open_monthly_plans'),
            onPressed: () => context.push(AppRoutes.monthlyPlans),
            child: const Text('จัดการแผนรายเดือน'),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              key: const Key('dashboard_scroll'),
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'ภาพรวมรายเดือน',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 12),
                MonthSelector(
                  selectedMonth: month,
                  onPrevious: notifier.previousMonth,
                  onNext: notifier.nextMonth,
                  onCurrentMonth: notifier.goToCurrentMonth,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.tonalIcon(
                      key: const Key('open_monthly_income'),
                      onPressed: () => context.push(AppRoutes.income),
                      icon: const Icon(Icons.payments_outlined),
                      label: const Text('จัดการรายรับรายเดือน'),
                    ),
                    FilledButton.icon(
                      key: const Key('dashboard_record_expense'),
                      onPressed: () => context.push(AppRoutes.dailyExpenses),
                      icon: const Icon(Icons.add),
                      label: const Text('บันทึกรายจ่าย'),
                    ),
                    OutlinedButton(
                      onPressed: () => context.push(AppRoutes.expensePlans),
                      child: const Text('แผนรายจ่าย'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ...overview.when(
                  loading: () => const [LoadingIndicator()],
                  error: (_, _) => [
                    ErrorState(
                      message: 'โหลดภาพรวมไม่สำเร็จ',
                      onRetry: () =>
                          ref.invalidate(dashboardOverviewProvider(month)),
                    ),
                  ],
                  data: (data) => data == null
                      ? [
                          EmptyState(
                            title: 'เดือนนี้ยังไม่มีแผนรายเดือน',
                            actionLabel: 'ไปที่แผนรายเดือน',
                            onAction: () =>
                                context.push(AppRoutes.monthlyPlans),
                          ),
                        ]
                      : _summary(context, month, today, data),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _summary(
    BuildContext context,
    YearMonth month,
    DateTime today,
    DashboardOverview data,
  ) {
    final income = data.budget.income.totals;
    final expenses = data.budget.expenses;
    final family = data.family;
    final pendingToday = data.budget.ledger.lines.where(
      (line) =>
          line.planned != null &&
          line.actual == null &&
          AppDateUtils.isSameDay(line.date, today),
    );
    final colors = Theme.of(context).colorScheme;

    return [
      Card(
        color: colors.primaryContainer,
        child: ListTile(
          title: const Text('เงินใช้จ่ายอิสระคาดการณ์'),
          subtitle: Text(
            MoneyFormatter.format(expenses.freeSpending(income.forecast)),
            key: const Key('dashboard_free_spending'),
            style: Theme.of(context).textTheme.headlineMedium
                ?.copyWith(color: colors.onPrimaryContainer),
          ),
          onTap: () => context.push(AppRoutes.budget),
        ),
      ),
      Card(
        child: Column(
          children: [
            _amount('รายรับคาดการณ์', income.forecast),
            _amount('รายรับสะสม', income.accrued),
            _amount('รายรับจริงในเดือน', income.received),
            _amount('รายจ่ายตามแผน', expenses.planned),
            _amount('รายจ่ายจริง', expenses.recorded),
            _amount('เหลือตามแผน', expenses.baseline(income.forecast)),
            _amount('ประหยัด', expenses.saved),
            _amount('เกินงบ', expenses.overspent),
          ],
        ),
      ),
      if (family != null)
        Card(
          child: ListTile(
            title: const Text('คาดว่าจะต้องชำระครอบครัว'),
            subtitle: Text(MoneyFormatter.format(family.forecast.due)),
            onTap: () => context.push(AppRoutes.family),
          ),
        ),
      if (month.contains(today))
        Card(
          child: Column(
            children: [
              _amount(
                'งบวันนี้',
                summarizeExpenses(
                  data.budget.ledger.lines,
                  date: today,
                ).planned,
              ),
              if (pendingToday.isEmpty)
                const ListTile(title: Text('วันนี้ไม่มีรายการรอบันทึก'))
              else
                for (final line in pendingToday)
                  ListTile(
                    title: Text(line.name),
                    subtitle: Text(
                      'รอบันทึก · ${MoneyFormatter.format(line.planned!.terms.amount)}',
                    ),
                    onTap: () => context.push(AppRoutes.dailyExpenses),
                  ),
            ],
          ),
        ),
    ];
  }

  Widget _amount(String title, Money amount) => ListTile(
    dense: true,
    title: Text(title),
    subtitle: Text(MoneyFormatter.format(amount)),
  );
}
