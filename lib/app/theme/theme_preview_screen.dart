import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:spendflow/app/theme/app_colors.dart';
import 'package:spendflow/app/theme/app_typography.dart';
import 'package:spendflow/core/constants/app_constants.dart';
import 'package:spendflow/core/utils/money_formatter.dart';
import 'package:spendflow/features/monthly_plan/presentation/providers/selected_month_provider.dart';
import 'package:spendflow/shared/domain/value_objects/money.dart';
import 'package:spendflow/shared/widgets/month_selector.dart';

class ThemePreviewScreen extends ConsumerWidget {
  final Widget? appBarAction;
  final Widget? overviewAction;

  const ThemePreviewScreen({super.key, this.appBarAction, this.overviewAction});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;

    final selectedMonth = ref.watch(selectedMonthProvider);

    final monthNotifier = ref.read(selectedMonthProvider.notifier);

    final income = Money.fromBaht(9250);
    final expenses = Money.fromBaht(9000);
    final savings = Money.fromBaht(200);

    final freeSpending = income - expenses + savings;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.appName),
        actions: [
          appBarAction ??
              const Padding(
                padding: EdgeInsets.only(right: 20),
                child: Icon(
                  Icons.account_balance_wallet_outlined,
                  color: AppColors.primaryDark,
                ),
              ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'APPLICATION FOUNDATION PREVIEW',
              style: textTheme.labelMedium?.copyWith(
                color: AppColors.textMuted,
                letterSpacing: 1,
              ),
            ),

            const SizedBox(height: 8),

            Text('ภาพรวมรายเดือน', style: textTheme.headlineMedium),

            const SizedBox(height: 16),

            if (overviewAction case final action?) ...[
              action,
              const SizedBox(height: 12),
            ],

            // Shared selected month
            MonthSelector(
              selectedMonth: selectedMonth,
              onPrevious: monthNotifier.previousMonth,
              onNext: monthNotifier.nextMonth,
              onCurrentMonth: monthNotifier.goToCurrentMonth,
            ),

            const SizedBox(height: 12),

            // Debug state
            Text(
              'SelectedMonth: '
              '${selectedMonth.toIsoString()}',
              key: const Key('selected_month_debug'),
              textAlign: TextAlign.center,
              style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
            ),

            const SizedBox(height: 24),

            // Free spending card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.primaryDark,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'เงินใช้จ่ายอิสระ',
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.primaryLight,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    MoneyFormatter.format(freeSpending),
                    style: AppTypography.amountLarge.copyWith(
                      color: AppColors.white,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    'ข้อมูลตัวอย่างสำหรับทดสอบระบบ',
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.primaryLight,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _SummaryCard(
                    title: 'รายได้',
                    amount: MoneyFormatter.format(income),
                    icon: Icons.south_west_rounded,
                    color: AppColors.incomeText,
                    backgroundColor: AppColors.incomeBackground,
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: _SummaryCard(
                    title: 'ค่าใช้จ่าย',
                    amount: MoneyFormatter.format(expenses),
                    icon: Icons.north_east_rounded,
                    color: AppColors.expenseText,
                    backgroundColor: AppColors.expenseBackground,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            Text('รายการค่าใช้จ่ายวันนี้', style: textTheme.titleMedium),

            const SizedBox(height: 12),

            Card(
              child: ListTile(
                leading: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.pendingBackground,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.restaurant_rounded,
                    color: AppColors.pendingText,
                  ),
                ),
                title: const Text('ค่าอาหารกลางวัน'),
                subtitle: const Text(
                  'รอบันทึกค่าใช้จ่าย',
                  style: TextStyle(color: AppColors.pendingText),
                ),
                trailing: Text(
                  MoneyFormatter.format(Money.fromBaht(70)),
                  style: textTheme.titleSmall,
                ),
              ),
            ),

            const SizedBox(height: 24),

            Text('ทดสอบองค์ประกอบ UI', style: textTheme.titleMedium),

            const SizedBox(height: 12),

            const TextField(
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'จำนวนเงิน',
                hintText: '0.00',
                prefixIcon: Icon(Icons.payments_outlined),
                suffixText: 'บาท',
              ),
            ),

            const SizedBox(height: 16),

            FilledButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('ทดสอบการแสดง SnackBar สำเร็จ')),
                );
              },
              icon: const Icon(Icons.add_rounded),
              label: const Text('บันทึกค่าใช้จ่าย'),
            ),

            const SizedBox(height: 12),

            OutlinedButton(
              onPressed: () {
                showDialog<void>(
                  context: context,
                  builder: (dialogContext) {
                    return AlertDialog(
                      title: const Text('ทดสอบ Dialog'),
                      content: const Text(
                        'SpendFlow รองรับการแสดงผลภาษาไทย'
                        ' และ Material Design 3',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () {
                            Navigator.of(dialogContext).pop();
                          },
                          child: const Text('ปิด'),
                        ),
                        FilledButton(
                          onPressed: () {
                            Navigator.of(dialogContext).pop();
                          },
                          child: const Text('ตกลง'),
                        ),
                      ],
                    );
                  },
                );
              },
              child: const Text('ดูรายละเอียด'),
            ),

            const SizedBox(height: 12),

            const FilledButton(
              onPressed: null,
              child: Text('ปุ่มที่ไม่สามารถใช้งานได้'),
            ),

            const SizedBox(height: 24),

            Text(
              AppConstants.appSlogan,
              textAlign: TextAlign.center,
              style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
            ),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String amount;
  final IconData icon;
  final Color color;
  final Color backgroundColor;

  const _SummaryCard({
    required this.title,
    required this.amount,
    required this.icon,
    required this.color,
    required this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color),
            ),

            const SizedBox(height: 12),

            Text(
              title,
              style: textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),

            const SizedBox(height: 4),

            Text(
              amount,
              style: AppTypography.amountSmall.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }
}
