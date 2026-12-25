import 'package:spendflow/shared/widgets/flow_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:spendflow/app/router/app_routes.dart';
import 'package:spendflow/core/clock/clock_provider.dart';

import 'package:spendflow/features/budget/presentation/budget_providers.dart';
import 'package:spendflow/features/monthly_plan/presentation/providers/selected_month_provider.dart';
import 'package:spendflow/shared/domain/value_objects/money.dart';
import 'package:spendflow/shared/widgets/empty_state.dart';
import 'package:spendflow/shared/widgets/error_state.dart';
import 'package:spendflow/shared/widgets/loading_indicator.dart';
import 'package:spendflow/features/monthly_plan/presentation/widgets/plan_month_selector.dart';

class BudgetScreen extends ConsumerStatefulWidget {
  const BudgetScreen({super.key});

  @override
  ConsumerState<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends ConsumerState<BudgetScreen> {
  DateTime? _date;

  @override
  Widget build(BuildContext context) {
    final month = ref.watch(selectedMonthProvider);
    final today = ref.watch(appClockProvider).today();
    final selected = _date;
    final day = selected != null && month.contains(selected)
        ? selected.day
        : month.contains(today)
        ? today.day
        : 1;
    final state = ref.watch(monthlyBudgetProvider(month));

    return Scaffold(
      appBar: AppBar(
        title: const Text('งบและเงินใช้จ่ายอิสระ'),
        leading: context.canPop()
            ? null
            : BackButton(onPressed: () => context.go(AppRoutes.expenses)),
      ),
      body: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const PlanMonthSelector(),
                const SizedBox(height: 12),
                ...state.when(
                  loading: () => const [LoadingIndicator()],
                  error: (_, _) => [
                    ErrorState(
                      message: 'โหลดงบไม่สำเร็จ',
                      onRetry: () {
                        ref.invalidate(monthlyBudgetProvider(month));
                      },
                    ),
                  ],
                  data: (data) {
                    if (data.ledger.monthlyPlanId == null) {
                      return [
                        EmptyState(
                          title: 'เดือนนี้ยังไม่มีแผนรายเดือน',
                          actionLabel: 'ไปที่แผนรายเดือน',
                          onAction: () => context.push(AppRoutes.monthlyPlans),
                        ),
                      ];
                    }
                    final monthly = data.expenses;
                    final income = data.income.totals.forecast;
                    final daily = summarizeExpenses(
                      data.ledger.lines,
                      date: DateTime(month.year, month.month, day),
                    );
                    return [
                      FlowBanner(
                        'เงินใช้จ่ายอิสระคาดการณ์',
                        monthly.freeSpending(income),
                      ),
                      flowGap,
                      FlowColumns(
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            FlowPanel('วิธีคำนวณ', [
                              _row('รายรับคาดการณ์', income),
                              _row('หักยอดจ่ายจริง', monthly.recorded),
                              _row('หักเงินกันไว้', monthly.reserved),
                            ]),
                            flowGap,
                            FlowPanel('เทียบกับแผนเดือน', [
                              _row(
                                'เหลือตามแผนเดือน',
                                monthly.baseline(income),
                              ),
                              _row('ประหยัดจากงบ', monthly.saved),
                              _row('เกินงบ', monthly.overspent),
                              _row('รายจ่ายนอกแผน', monthly.unplanned),
                            ]),
                          ],
                        ),
                        FlowPanel('งบรายวัน', [
                          DropdownButtonFormField<int>(
                            key: ValueKey(month),
                            initialValue: day,
                            decoration: const InputDecoration(
                              labelText: 'งบของวันที่',
                            ),
                            items: [
                              for (
                                var date = 1;
                                date <= month.daysInMonth;
                                date++
                              )
                                DropdownMenuItem(
                                  value: date,
                                  child: Text('$date'),
                                ),
                            ],
                            onChanged: (day) {
                              if (day != null) {
                                setState(
                                  () => _date = DateTime(
                                    month.year,
                                    month.month,
                                    day,
                                  ),
                                );
                              }
                            },
                          ),
                          flowGap,
                          _row('งบจ่ายเอง', daily.plannedSelf),
                          _row('งบที่ครอบครัวจ่าย', daily.plannedFamily),
                          _row('ยอดที่บันทึกแล้ว', daily.recorded),
                          _row(
                            'กันไว้สำหรับรายการที่ยังไม่บันทึก',
                            daily.reserved,
                          ),
                          OutlinedButton(
                            onPressed: () => context.push(
                              '${AppRoutes.dailyExpenses}?day=$day',
                            ),
                            child: const Text('ดูรายการวันที่เลือก'),
                          ),
                        ]),
                      ),
                    ];
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(String title, Money amount) => FlowMetric(title, amount);
}
