import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'package:spendflow/app/router/app_routes.dart';
import 'package:spendflow/app/theme/app_colors.dart';
import 'package:spendflow/features/settings/presentation/widgets/database_status_card.dart';
import 'package:spendflow/shared/widgets/empty_state.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('ตั้งค่า')),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const EmptyState(
              title: 'การตั้งค่า SpendFlow',
              description:
                  'จัดการหมวดหมู่ การสำรองข้อมูล '
                  'และการตั้งค่าทั่วไปของแอป',
              icon: Icons.settings_outlined,
            ),

            const SizedBox(height: 8),

            Text(
              'อยู่ระหว่างการพัฒนา',
              key: const Key('feature_placeholder_status'),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.textMuted,
              ),
            ),

            const SizedBox(height: 24),

            Card(
              child: ListTile(
                leading: const Icon(Icons.calendar_month_outlined),
                title: const Text('จัดการแผนรายเดือน'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push(AppRoutes.monthlyPlans),
              ),
            ),
            const SizedBox(height: 24),

            Text('Application Foundation', style: theme.textTheme.titleMedium),

            const SizedBox(height: 12),

            const DatabaseStatusCard(),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
