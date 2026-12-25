import 'package:spendflow/shared/widgets/flow_ui.dart';
import 'package:spendflow/features/budget/presentation/budget_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:spendflow/app/router/app_routes.dart';
import 'package:spendflow/features/expense/presentation/screens/record_editor.dart';
import 'package:spendflow/core/clock/clock_provider.dart';
import 'package:spendflow/core/utils/date_utils.dart';
import 'package:spendflow/features/expense/data/expense_tracking_repository.dart';
import 'package:spendflow/features/expense/presentation/expense_tracking_providers.dart';
import 'package:spendflow/features/reports/presentation/report_provider.dart';
import 'package:spendflow/features/monthly_plan/presentation/providers/selected_month_provider.dart';
import 'package:spendflow/shared/domain/value_objects/year_month.dart';
import 'package:spendflow/shared/widgets/empty_state.dart';
import 'package:spendflow/shared/widgets/error_state.dart';
import 'package:spendflow/shared/widgets/loading_indicator.dart';

class DailyExpensesScreen extends ConsumerStatefulWidget {
  const DailyExpensesScreen({super.key, this.initialDay});
  final int? initialDay;

  @override
  ConsumerState<DailyExpensesScreen> createState() =>
      _DailyExpensesScreenState();
}

class _DailyExpensesScreenState extends ConsumerState<DailyExpensesScreen> {
  late DateTime _selected = _initialDate();

  DateTime _initialDate() {
    final month = ref.read(selectedMonthProvider);
    final today = ref.read(appClockProvider).today();
    final day = widget.initialDay;
    if (day != null && day >= 1 && day <= month.daysInMonth) {
      return DateTime(month.year, month.month, day);
    }
    return month.contains(today) ? today : month.firstDay;
  }

  Future<void> _pick() async {
    final today = ref.read(appClockProvider).today();
    final date = await showDatePicker(
      context: context,
      firstDate: DateTime(1),
      lastDate: DateTime(9999, 12, 31),
      initialDate: _selected,
      currentDate: today,
    );
    if (!mounted || date == null) return;
    ref.read(selectedMonthProvider.notifier).selectDate(date);
    setState(() => _selected = date);
  }

  Future<void> _delete(YearMonth month, ExpenseLine line) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('ลบรายจ่ายนอกแผน'),
        content: Text('ต้องการลบ ${line.name} หรือไม่'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('ยกเลิก'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('ลบ'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    try {
      await ref
          .read(expenseTrackingRepositoryProvider)
          .deleteUnplanned(line.actual!.id);
      if (mounted) {
        ref.invalidate(expenseLedgerProvider(month));
        ref.invalidate(reportProvider);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('ลบไม่สำเร็จ')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final month = YearMonth.fromDate(_selected);
    final today = ref.watch(appClockProvider).today();
    final ledger = ref.watch(expenseLedgerProvider(month));
    final editable = !_selected.isAfter(today);
    return Scaffold(
      appBar: AppBar(
        title: const Text('รายจ่ายรายวัน'),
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
                OutlinedButton.icon(
                  onPressed: _pick,
                  icon: const Icon(Icons.calendar_month_outlined),
                  label: Text(AppDateUtils.formatThaiDate(_selected)),
                ),
                const SizedBox(height: 12),
                ...ledger.when(
                  loading: () => const [LoadingIndicator()],
                  error: (_, _) => [
                    ErrorState(
                      message: 'โหลดรายจ่ายรายวันไม่สำเร็จ',
                      onRetry: () =>
                          ref.invalidate(expenseLedgerProvider(month)),
                    ),
                  ],
                  data: (data) => _body(data, month, editable),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _body(ExpenseLedger data, YearMonth month, bool editable) {
    if (data.monthlyPlanId == null) {
      return [
        EmptyState(
          title: 'เดือนนี้ยังไม่มีแผนรายเดือน',
          actionLabel: 'ไปที่แผนรายเดือน',
          onAction: () => context.push(AppRoutes.monthlyPlans),
        ),
      ];
    }
    final lines = data.lines
        .where((line) => AppDateUtils.isSameDay(_selected, line.date))
        .toList();
    Widget group(bool planned) {
      final rows = lines.where((e) => (e.planId != null) == planned);
      return FlowPanel(planned ? 'ตามแผน' : 'นอกแผน', [
        if (rows.isEmpty) const Text('ไม่มีรายการ'),
        for (final line in rows)
          ExpenseActionRow(
            line: line,
            editable: editable,
            onDelete: editable && line.actual != null && line.planId == null
                ? () => _delete(month, line)
                : null,
          ),
      ]);
    }

    return [
      FlowBanner('จ่ายแล้วในวันที่เลือก', summarizeExpenses(lines).recorded),
      flowGap,
      FlowColumns(group(true), group(false)),
      flowGap,
      if (editable)
        FilledButton.icon(
          key: const Key('add_unplanned_expense'),
          onPressed: () => openExpenseEditor(context, _selected),
          icon: const Icon(Icons.add),
          label: const Text('เพิ่มรายจ่ายนอกแผน'),
        ),
      if (lines.isEmpty) const EmptyState(title: 'วันนี้ไม่มีรายการรายจ่าย'),
    ];
  }
}
