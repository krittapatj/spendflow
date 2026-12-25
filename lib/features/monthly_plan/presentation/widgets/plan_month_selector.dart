import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendflow/features/monthly_plan/presentation/providers/selected_month_provider.dart';
import 'package:spendflow/features/monthly_plan/presentation/widgets/monthly_plan_month_picker.dart';
import 'package:spendflow/shared/domain/value_objects/year_month.dart';
import 'package:spendflow/shared/widgets/month_selector.dart';

class PlanMonthSelector extends ConsumerWidget {
  const PlanMonthSelector({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month = ref.watch(selectedMonthProvider);
    final notifier = ref.read(selectedMonthProvider.notifier);
    return MonthSelector(
      selectedMonth: month,
      onPrevious: notifier.previousMonth,
      onNext: notifier.nextMonth,
      onCurrentMonth: notifier.goToCurrentMonth,
      onPick: () async {
        final next = await showDialog<YearMonth>(
          context: context,
          builder: (_) => MonthlyPlanMonthPicker(initialMonth: month),
        );
        if (context.mounted && next != null) notifier.selectMonth(next);
      },
    );
  }
}
