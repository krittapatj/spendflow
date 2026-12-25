import 'package:material_ui/material_ui.dart';

import 'package:spendflow/app/theme/app_colors.dart';
import 'package:spendflow/core/utils/date_utils.dart';
import 'package:spendflow/shared/domain/value_objects/year_month.dart';

class MonthSelector extends StatelessWidget {
  final YearMonth selectedMonth;
  final VoidCallback? onPick;

  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onCurrentMonth;

  const MonthSelector({
    super.key,
    required this.selectedMonth,
    this.onPick,
    required this.onPrevious,
    required this.onNext,
    required this.onCurrentMonth,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    if (onPick != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            key: const Key('previous_month_button'),
            tooltip: 'เดือนก่อนหน้า',
            onPressed: selectedMonth.year == 1 && selectedMonth.month == 1
                ? null
                : onPrevious,
            icon: const Icon(Icons.chevron_left),
          ),
          Flexible(
            child: TextButton(
              onPressed: onPick,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                backgroundColor: const Color(0xffe4f4f1),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      AppDateUtils.formatThaiMonth(selectedMonth),
                      key: const Key('selected_month_label'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                  const Icon(Icons.expand_more, size: 17),
                ],
              ),
            ),
          ),
          IconButton(
            key: const Key('next_month_button'),
            tooltip: 'เดือนถัดไป',
            onPressed: selectedMonth.year == 9999 && selectedMonth.month == 12
                ? null
                : onNext,
            icon: const Icon(Icons.chevron_right),
          ),
          IconButton(
            key: const Key('current_month_button'),
            tooltip: 'กลับไปเดือนปัจจุบัน',
            onPressed: onCurrentMonth,
            icon: const Icon(Icons.today_outlined, size: 20),
          ),
        ],
      );
    }
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                IconButton(
                  key: const Key('previous_month_button'),
                  onPressed: selectedMonth.year == 1 && selectedMonth.month == 1
                      ? null
                      : onPrevious,
                  tooltip: 'เดือนก่อนหน้า',
                  icon: const Icon(Icons.chevron_left_rounded),
                ),

                Expanded(
                  child: Column(
                    children: [
                      Text(
                        'เดือนที่เลือก',
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Text(
                        AppDateUtils.formatThaiMonth(selectedMonth),
                        key: const Key('selected_month_label'),
                        textAlign: TextAlign.center,
                        style: textTheme.titleMedium,
                      ),
                    ],
                  ),
                ),

                IconButton(
                  key: const Key('next_month_button'),
                  onPressed:
                      selectedMonth.year == 9999 && selectedMonth.month == 12
                      ? null
                      : onNext,
                  tooltip: 'เดือนถัดไป',
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),

            const SizedBox(height: 4),

            TextButton.icon(
              key: const Key('current_month_button'),
              onPressed: onCurrentMonth,
              icon: const Icon(Icons.today_outlined, size: 18),
              label: const Text('กลับไปเดือนปัจจุบัน'),
            ),
          ],
        ),
      ),
    );
  }
}
