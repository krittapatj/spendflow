import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:spendflow/app/router/app_routes.dart';
import 'package:spendflow/core/errors/app_exception.dart';
import 'package:spendflow/core/utils/date_utils.dart';
import 'package:spendflow/features/monthly_plan/domain/entities/monthly_plan.dart';
import 'package:spendflow/features/monthly_plan/presentation/providers/monthly_plan_providers.dart';
import 'package:spendflow/features/monthly_plan/presentation/providers/selected_month_provider.dart';
import 'package:spendflow/features/monthly_plan/presentation/widgets/monthly_plan_card.dart';
import 'package:spendflow/shared/widgets/empty_state.dart';
import 'package:spendflow/shared/widgets/error_state.dart';
import 'package:spendflow/shared/widgets/loading_indicator.dart';

class MonthlyPlanListScreen extends ConsumerStatefulWidget {
  const MonthlyPlanListScreen({super.key});

  @override
  ConsumerState<MonthlyPlanListScreen> createState() =>
      _MonthlyPlanListScreenState();
}

class _MonthlyPlanListScreenState extends ConsumerState<MonthlyPlanListScreen> {
  int? _deletingId;

  Future<void> _confirmDelete(MonthlyPlan plan) async {
    final month = AppDateUtils.formatThaiMonth(plan.yearMonth);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('ลบแผนรายเดือน'),
        content: Text('ต้องการลบแผนเดือน $month หรือไม่'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('ยกเลิก'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('ลบแผน'),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true || _deletingId != null) return;
    setState(() => _deletingId = plan.id);
    try {
      await ref.read(monthlyPlanServiceProvider).delete(plan.id);
      if (mounted) _showMessage('ลบแผนเดือน $month แล้ว');
    } on AppException catch (error) {
      if (mounted) _showMessage(error.message);
    } catch (_) {
      if (mounted) _showMessage('ลบแผนรายเดือนไม่สำเร็จ กรุณาลองอีกครั้ง');
    } finally {
      if (mounted) setState(() => _deletingId = null);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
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
            constraints: const BoxConstraints(maxWidth: 620),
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

                      return ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                        itemCount: plans.length + 1,
                        itemBuilder: (context, index) {
                          if (index == 0) {
                            return Padding(
                              padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
                              child: Text('แผนทั้งหมด ${plans.length} รายการ'),
                            );
                          }

                          final plan = plans[index - 1];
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
                            onDelete: _deletingId == null
                                ? () => _confirmDelete(plan)
                                : null,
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
