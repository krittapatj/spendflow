import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:spendflow/app/theme/app_colors.dart';
import 'package:spendflow/core/utils/date_utils.dart';
import 'package:spendflow/features/monthly_plan/presentation/providers/selected_month_provider.dart';

class RoutePlaceholderScreen extends ConsumerWidget {
  final String title;
  final String description;
  final IconData icon;
  final String routePath;

  const RoutePlaceholderScreen({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
    required this.routePath,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final selectedMonth = ref.watch(selectedMonthProvider);

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Icon(icon, size: 44, color: AppColors.primaryDark),
                ),

                const SizedBox(height: 24),

                Text(
                  title,
                  key: const Key('placeholder_title'),
                  style: theme.textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 8),

                Text(
                  description,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 24),

                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Text('เดือนที่เลือก', style: theme.textTheme.bodySmall),
                        const SizedBox(height: 4),
                        Text(
                          AppDateUtils.formatThaiMonth(selectedMonth),
                          key: const Key('placeholder_selected_month'),
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 12),
                        const Divider(),
                        const SizedBox(height: 12),
                        Text(
                          routePath,
                          key: const Key('placeholder_route_path'),
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                Text(
                  'อยู่ระหว่างการพัฒนา',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
