import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'package:spendflow/app/router/app_routes.dart';
import 'package:spendflow/app/theme/theme_preview_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ThemePreviewScreen(
      overviewAction: FilledButton.tonalIcon(
        key: const Key('open_monthly_income'),
        onPressed: () => context.push(AppRoutes.income),
        icon: const Icon(Icons.payments_outlined),
        label: const Text('จัดการรายรับรายเดือน'),
      ),
      appBarAction: TextButton(
        key: const Key('open_monthly_plans'),
        onPressed: () => context.push(AppRoutes.monthlyPlans),
        child: const Text('จัดการแผนรายเดือน'),
      ),
    );
  }
}
