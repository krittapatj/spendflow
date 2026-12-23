import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:spendflow/app/theme/app_colors.dart';
import 'package:spendflow/features/monthly_plan/presentation/providers/selected_month_provider.dart';
import 'package:spendflow/shared/widgets/empty_state.dart';
import 'package:spendflow/shared/widgets/month_selector.dart';

class FeaturePlaceholder extends ConsumerWidget {
  final String title;
  final String emptyTitle;
  final String description;
  final IconData icon;
  final bool showMonthSelector;
  final Widget? action;

  const FeaturePlaceholder({
    super.key,
    required this.title,
    required this.emptyTitle,
    required this.description,
    required this.icon,
    this.showMonthSelector = true,
    this.action,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight > 40
                      ? constraints.maxHeight - 40
                      : 0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (showMonthSelector) ...[
                      Consumer(
                        builder: (context, ref, child) {
                          final selectedMonth = ref.watch(
                            selectedMonthProvider,
                          );

                          final notifier = ref.read(
                            selectedMonthProvider.notifier,
                          );

                          return MonthSelector(
                            selectedMonth: selectedMonth,
                            onPrevious: notifier.previousMonth,
                            onNext: notifier.nextMonth,
                            onCurrentMonth: notifier.goToCurrentMonth,
                          );
                        },
                      ),
                      const SizedBox(height: 24),
                    ],
                    ?action,
                    EmptyState(
                      icon: icon,
                      title: emptyTitle,
                      description: description,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'อยู่ระหว่างการพัฒนา',
                      key: const Key('feature_placeholder_status'),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.textMuted,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
