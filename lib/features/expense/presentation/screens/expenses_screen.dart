import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:spendflow/app/router/app_routes.dart';
import 'package:spendflow/features/monthly_plan/presentation/providers/selected_month_provider.dart';
import 'package:spendflow/shared/widgets/month_selector.dart';

class ExpensesScreen extends ConsumerWidget {
  const ExpensesScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month = ref.watch(selectedMonthProvider);
    final notifier = ref.read(selectedMonthProvider.notifier);
    return Scaffold(
      appBar: AppBar(title: const Text('รายการ')),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            MonthSelector(
              selectedMonth: month,
              onPrevious: notifier.previousMonth,
              onNext: notifier.nextMonth,
              onCurrentMonth: notifier.goToCurrentMonth,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              key: const Key('open_daily_expenses'),
              onPressed: () => context.push(AppRoutes.dailyExpenses),
              icon: const Icon(Icons.receipt_long_outlined),
              label: const Text('บันทึกรายจ่ายรายวัน'),
            ),
            OutlinedButton.icon(
              onPressed: () => context.push(AppRoutes.budget),
              icon: const Icon(Icons.account_balance_wallet_outlined),
              label: const Text('งบและเงินใช้จ่ายอิสระ'),
            ),
            OutlinedButton.icon(
              onPressed: () => context.push(AppRoutes.family),
              icon: const Icon(Icons.groups_outlined),
              label: const Text('ชำระเงินกับครอบครัว'),
            ),
            FilledButton.tonalIcon(
              key: const Key('open_expense_plans'),
              onPressed: () => context.push(AppRoutes.expensePlans),
              icon: const Icon(Icons.event_note_outlined),
              label: const Text('จัดการแผนรายจ่าย'),
            ),
          ],
        ),
      ),
    );
  }
}
