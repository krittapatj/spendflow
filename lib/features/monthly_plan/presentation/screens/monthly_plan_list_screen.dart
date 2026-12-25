import 'package:spendflow/shared/widgets/flow_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:spendflow/app/router/app_routes.dart';

import 'package:spendflow/features/monthly_plan/presentation/providers/monthly_plan_providers.dart';
import 'package:spendflow/features/monthly_plan/presentation/providers/selected_month_provider.dart';
import 'package:spendflow/features/monthly_plan/presentation/widgets/monthly_plan_card.dart';
import 'package:spendflow/shared/widgets/empty_state.dart';
import 'package:spendflow/shared/widgets/error_state.dart';
import 'package:spendflow/shared/widgets/loading_indicator.dart';

class MonthlyPlanListScreen extends ConsumerWidget {
  const MonthlyPlanListScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plans = ref.watch(monthlyPlansProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('แผนรายเดือน'),
        leading: context.canPop()
            ? null
            : BackButton(onPressed: () => context.go(AppRoutes.dashboard)),
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: Column(
              children: [
                Expanded(
                  child: plans.when(
                    loading: () => const LoadingIndicator(),
                    error: (error, stack) => SingleChildScrollView(
                      child: ErrorState(
                        message: 'โหลดแผนรายเดือนไม่สำเร็จ',
                        onRetry: () => ref.invalidate(monthlyPlansProvider),
                      ),
                    ),
                    data: (plans) {
                      if (plans.isEmpty) {
                        return const SingleChildScrollView(
                          child: EmptyState(
                            title: 'ยังไม่มีแผนรายเดือน',
                            description: 'สร้างแผนเพื่อเริ่มตั้งค่าสำหรับเดือนที่ต้องการ',
                            icon: Icons.calendar_month_outlined,
                          ),
                        );
                      }

                      Widget item(int index) {
                        final plan = plans[index];
                        return MonthlyPlanCard(
                          plan: plan,
                          onOpen: () {
                            ref
                                .read(selectedMonthProvider.notifier)
                                .selectMonth(plan.yearMonth);
                            context.go(AppRoutes.dashboard);
                          },
                          onEdit: () => context.push(
                            AppRoutes.monthlyPlanEditLocation(plan.id),
                          ),
                        );
                      }

                      return LayoutBuilder(
                        builder: (context, c) {
                          final wide = flowWide(context, c.maxWidth - 32);
                          return ListView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                            itemCount:
                                (wide
                                    ? (plans.length + 1) ~/ 2
                                    : plans.length) +
                                1,
                            itemBuilder: (context, index) {
                              if (index == 0) {
                                return Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    4,
                                    0,
                                    4,
                                    8,
                                  ),
                                  child: Text(
                                    'แผนทั้งหมด ${plans.length} รายการ',
                                  ),
                                );
                              }

                              final i = (index - 1) * (wide ? 2 : 1);
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: wide
                                    ? FlowColumns(
                                        item(i),
                                        i + 1 < plans.length
                                            ? item(i + 1)
                                            : const SizedBox.shrink(),
                                      )
                                    : item(i),
                              );
                            },
                          );
                        },
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      key: const Key('create_monthly_plan'),
                      onPressed: () =>
                          context.push(AppRoutes.createMonthlyPlan),
                      icon: const Icon(Icons.add),
                      label: const Text('สร้างแผนรายเดือน'),
                    ),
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
