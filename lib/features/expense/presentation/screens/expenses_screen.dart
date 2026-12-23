import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendflow/app/router/app_routes.dart';

import 'package:spendflow/shared/widgets/feature_placeholder.dart';

class ExpensesScreen extends StatelessWidget {
  const ExpensesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FeaturePlaceholder(
      action: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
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
      title: 'รายการ',
      emptyTitle: 'ยังไม่มีรายการค่าใช้จ่าย',
      description:
          'วางแผนค่าใช้จ่าย '
          'และบันทึกค่าใช้จ่ายรายวันของคุณ',
      icon: Icons.receipt_long_outlined,
    );
  }
}
