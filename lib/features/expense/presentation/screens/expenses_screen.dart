import 'package:spendflow/core/utils/money_formatter.dart';
import 'package:spendflow/core/clock/clock_provider.dart';
import 'package:spendflow/features/expense/presentation/screens/record_editor.dart';
import 'package:spendflow/shared/widgets/flow_ui.dart';
import 'package:spendflow/features/budget/presentation/budget_providers.dart';
import 'package:spendflow/features/expense/presentation/expense_tracking_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:spendflow/app/router/app_routes.dart';
import 'package:spendflow/features/monthly_plan/presentation/providers/selected_month_provider.dart';
import 'package:spendflow/features/monthly_plan/presentation/widgets/plan_month_selector.dart';

class ExpensesScreen extends ConsumerWidget {
  const ExpensesScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month = ref.watch(selectedMonthProvider);
    final ledger = ref.watch(expenseLedgerProvider(month)).value;
    final today = ref.watch(appClockProvider).today();
    final totals = ledger?.monthlyPlanId == null
        ? null
        : summarizeExpenses(ledger!.lines);

    return Scaffold(
      appBar: AppBar(title: const Text('รายการ')),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const PlanMonthSelector(),
                flowGap,
                if (totals != null) ...[
                  FlowBanner(
                    'จ่ายแล้วเดือนนี้',
                    totals.recorded,
                    caption: 'กันไว้ ${MoneyFormatter.format(totals.reserved)}',
                  ),
                  flowGap,
                ],
                FilledButton.icon(
                  icon: const Icon(Icons.add),
                  label: const Text('บันทึกรายจ่าย'),
                  onPressed: () {
                    if (ledger?.monthlyPlanId == null ||
                        !month.contains(today)) {
                      context.push(AppRoutes.dailyExpenses);
                      return;
                    }
                    final pending = ledger!.lines
                        .where(
                          (e) => e.date.day == today.day && e.actual == null,
                        )
                        .toList();
                    if (pending.length > 1) {
                      context.push(
                        '${AppRoutes.dailyExpenses}?day=${today.day}',
                      );
                    } else {
                      openExpenseEditor(
                        context,
                        today,
                        line: pending.firstOrNull,
                      );
                    }
                  },
                ),
                flowGap,
                FlowColumns(
                  FlowPanel('รายการของฉัน', [
                    FlowLink(
                      Icons.receipt_long_outlined,
                      'รายจ่ายรายวัน',
                      'ดูและแก้ไขยอดจริง',
                      () => context.push(AppRoutes.dailyExpenses),
                      key: const Key('open_daily_expenses'),
                    ),
                    FlowLink(
                      Icons.account_balance_wallet_outlined,
                      'งบและเงินใช้จ่ายอิสระ',
                      'ดูยอดกันไว้และงบรายวัน',
                      () => context.push(AppRoutes.budget),
                    ),
                    FlowLink(
                      Icons.groups_outlined,
                      'ชำระเงินกับครอบครัว',
                      'ดูยอดค้างและประวัติ',
                      () => context.push(AppRoutes.family),
                    ),
                  ]),
                  FlowPanel('จัดการแผน', [
                    FlowLink(
                      Icons.folder_outlined,
                      'แผนรายเดือน',
                      'เลือกเดือนหรือสร้างแผน',
                      () => context.push(AppRoutes.monthlyPlans),
                    ),
                    FlowLink(
                      Icons.payments_outlined,
                      'รายรับรายเดือน',
                      'บันทึกยอดรับจริง',
                      () => context.push(AppRoutes.income),
                    ),
                    FlowLink(
                      Icons.restaurant_outlined,
                      'จัดการแผนรายจ่าย',
                      'กำหนดงบและวันที่จ่าย',
                      () => context.push(AppRoutes.expensePlans),
                      warm: true,
                      key: const Key('open_expense_plans'),
                    ),
                  ]),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
