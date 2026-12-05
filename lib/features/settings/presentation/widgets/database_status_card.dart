import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:spendflow/app/theme/app_colors.dart';
import 'package:spendflow/features/settings/presentation/providers/database_status_provider.dart';
import 'package:spendflow/shared/widgets/loading_indicator.dart';
import 'package:spendflow/shared/widgets/error_state.dart';

class DatabaseStatusCard extends ConsumerWidget {
  const DatabaseStatusCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(databaseStatusProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: status.when(
          loading: () =>
              const LoadingIndicator(message: 'กำลังตรวจสอบฐานข้อมูล...'),

          error: (error, stackTrace) => ErrorState(
            message: 'ไม่สามารถเปิดฐานข้อมูลได้',
            onRetry: () {
              ref.invalidate(databaseStatusProvider);
            },
          ),

          data: (data) => _DatabaseStatusContent(
            status: data,
            onRefresh: () {
              ref.invalidate(databaseStatusProvider);
            },
          ),
        ),
      ),
    );
  }
}

class _DatabaseStatusContent extends StatelessWidget {
  final DatabaseStatus status;
  final VoidCallback onRefresh;

  const _DatabaseStatusContent({required this.status, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.storage_rounded, color: AppColors.primaryDark),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'ฐานข้อมูลภายในเครื่อง',
                style: theme.textTheme.titleMedium,
              ),
            ),
            IconButton(
              key: const Key('database_refresh_button'),
              onPressed: onRefresh,
              tooltip: 'ตรวจสอบอีกครั้ง',
              icon: const Icon(Icons.refresh_rounded),
            ),
          ],
        ),

        const SizedBox(height: 16),

        _StatusRow(
          label: 'Database',
          value: status.isHealthy ? 'พร้อมใช้งาน' : 'ผิดปกติ',
          valueColor: status.isHealthy ? AppColors.incomeText : AppColors.error,
        ),

        const Divider(),

        _StatusRow(
          label: 'Foreign Keys',
          value: status.foreignKeysEnabled ? 'Enabled' : 'Disabled',
          valueColor: status.foreignKeysEnabled
              ? AppColors.incomeText
              : AppColors.error,
        ),

        const Divider(),

        _StatusRow(label: 'Schema Version', value: '${status.schemaVersion}'),

        const Divider(),

        _StatusRow(
          label: 'App Settings',
          value: '${status.settingsCount} รายการ',
        ),

        const Divider(),

        _StatusRow(label: 'Day Types', value: '${status.dayTypesCount} รายการ'),

        const Divider(),

        _StatusRow(
          label: 'Monthly Plans',
          value: '${status.monthlyPlansCount} รายการ',
        ),

        const SizedBox(height: 16),

        Text(
          'SQLite + Drift • Offline Storage',
          style: theme.textTheme.bodySmall?.copyWith(
            color: AppColors.textMuted,
          ),
        ),
      ],
    );
  }
}

class _StatusRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _StatusRow({required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(fontWeight: FontWeight.w600, color: valueColor),
            ),
          ),
        ],
      ),
    );
  }
}
