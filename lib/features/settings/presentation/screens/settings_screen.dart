import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'package:spendflow/app/router/app_routes.dart';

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

            Card(
              child: ListTile(
                leading: const Icon(Icons.tune),
                title: const Text('ค่าตั้งต้นและหมวดหมู่'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push(AppRoutes.categories),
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

            Card(
              child: ListTile(
                leading: const Icon(Icons.backup_outlined),
                title: const Text('สำรองและกู้คืนข้อมูล'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push(AppRoutes.backupRestore),
              ),
            ),
            const SizedBox(height: 24),
            Text('ฐานข้อมูลในเครื่อง', style: theme.textTheme.titleMedium),

            const SizedBox(height: 12),

            const DatabaseStatusCard(),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
