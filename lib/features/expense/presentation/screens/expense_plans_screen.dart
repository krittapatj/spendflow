import 'package:spendflow/shared/widgets/flow_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:spendflow/app/router/app_routes.dart';
import 'package:spendflow/core/clock/clock_provider.dart';
import 'package:spendflow/core/utils/date_utils.dart';
import 'package:spendflow/core/utils/money_formatter.dart';
import 'package:spendflow/features/expense/data/expense_plan_repository.dart';
import 'package:spendflow/features/expense/presentation/expense_plan_providers.dart';
import 'package:spendflow/features/expense/presentation/expense_tracking_providers.dart';
import 'package:spendflow/features/reports/presentation/report_provider.dart';
import 'package:spendflow/features/expense/presentation/screens/expense_plan_editor.dart';
import 'package:spendflow/features/monthly_plan/presentation/providers/selected_month_provider.dart';
import 'package:spendflow/shared/domain/value_objects/money.dart';
import 'package:spendflow/shared/domain/value_objects/year_month.dart';
import 'package:spendflow/shared/widgets/empty_state.dart';
import 'package:spendflow/shared/widgets/error_state.dart';
import 'package:spendflow/shared/widgets/loading_indicator.dart';
import 'package:spendflow/features/monthly_plan/presentation/widgets/plan_month_selector.dart';

enum _PlanAction { edit, close, delete }

class ExpensePlansScreen extends ConsumerStatefulWidget {
  const ExpensePlansScreen({super.key});

  @override
  ConsumerState<ExpensePlansScreen> createState() => _ExpensePlansScreenState();
}

class _ExpensePlansScreenState extends ConsumerState<ExpensePlansScreen> {
  bool _deleting = false;

  Future<void> _edit(
    YearMonth month,
    ExpenseMonth data, {
    ExpenseEntry? entry,
    bool closing = false,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => ExpensePlanEditor(
        month: month,
        today: ref.read(appClockProvider).today(),
        dayTypes: data.dayTypes,
        categories: data.categories,
        entry: entry,
        closing: closing,
        onSave: (name, category, version) async {
          await ref
              .read(expensePlanRepositoryProvider)
              .save(
                monthlyPlanId: data.planId!,
                name: name,
                category: category,
                version: version,
                id: entry?.plan.id,
              );
          if (mounted) {
            ref.invalidate(expenseMonthProvider(month));
            ref.invalidate(expenseLedgerProvider(month));
            ref.invalidate(reportProvider);
          }
        },
      ),
    );
  }

  Future<void> _delete(YearMonth month, ExpenseEntry entry) async {
    if (_deleting) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('ลบแผนรายจ่าย'),
        content: Text('ต้องการลบ ${entry.plan.name} หรือไม่'),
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
    setState(() => _deleting = true);
    try {
      await ref.read(expensePlanRepositoryProvider).delete(entry.plan.id);
      if (mounted) {
        ref.invalidate(expenseMonthProvider(month));
        ref.invalidate(expenseLedgerProvider(month));
        ref.invalidate(reportProvider);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('ลบแผนไม่สำเร็จ กรุณาลองอีกครั้ง')),
        );
      }
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final month = ref.watch(selectedMonthProvider);
    final state = ref.watch(expenseMonthProvider(month));

    return Scaffold(
      appBar: AppBar(
        title: const Text('แผนรายจ่าย'),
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
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                const PlanMonthSelector(),
                const SizedBox(height: 12),
                ...state.when(
                  loading: () => const [LoadingIndicator()],
                  error: (_, _) => [
                    ErrorState(
                      message: 'โหลดแผนรายจ่ายไม่สำเร็จ',
                      onRetry: () =>
                          ref.invalidate(expenseMonthProvider(month)),
                    ),
                  ],
                  data: (data) => _body(month, data),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _body(YearMonth month, ExpenseMonth data) {
    if (data.planId == null) {
      return [
        EmptyState(
          title: 'เดือนนี้ยังไม่มีแผนรายเดือน',
          actionLabel: 'ไปที่แผนรายเดือน',
          onAction: () => context.push(AppRoutes.monthlyPlans),
        ),
      ];
    }
    final total = data.entries
        .expand((entry) => entry.occurrences)
        .fold(const Money.zero(), (total, item) => total + item.terms.amount);

    return [
      FlowBanner(
        'รายจ่ายตามแผน',
        total,
        valueKey: const Key('expense_plan_total'),
        caption: '${data.entries.length} แผน',
      ),
      const SizedBox(height: 12),
      FilledButton.icon(
        key: const Key('add_expense_plan'),
        icon: const Icon(Icons.add),
        label: const Text('เพิ่มแผนรายจ่าย'),
        onPressed: _deleting ? null : () => _edit(month, data),
      ),
      if (data.entries.isEmpty)
        const EmptyState(
          title: 'ยังไม่มีแผนรายจ่าย',
          icon: Icons.receipt_long_outlined,
        ),
      for (var i = 0; i < data.entries.length; i += 2) ...[
        flowGap,
        FlowColumns(
          _card(month, data, data.entries[i]),
          i + 1 < data.entries.length
              ? _card(month, data, data.entries[i + 1])
              : const SizedBox.shrink(),
        ),
      ],
    ];
  }

  Widget _card(YearMonth month, ExpenseMonth data, ExpenseEntry entry) {
    final version = entry.versions.last;
    final total = entry.occurrences.fold(
      const Money.zero(),
      (total, item) => total + item.terms.amount,
    );
    return Card(
      child: Column(
        children: [
          ExpansionTile(
            key: PageStorageKey('expense_plan_${entry.plan.id}'),
            title: Text(entry.plan.name),
            subtitle: Text(
              '${entry.category} · ${MoneyFormatter.format(total)}'
              '${version.rule == null ? ' · ปิดแผน' : ''}',
            ),
            leading: PopupMenuButton<_PlanAction>(
              tooltip: 'จัดการแผนรายจ่าย',
              enabled: !_deleting,
              onSelected: (action) {
                switch (action) {
                  case _PlanAction.edit:
                    _edit(month, data, entry: entry);
                  case _PlanAction.close:
                    _edit(month, data, entry: entry, closing: true);
                  case _PlanAction.delete:
                    _delete(month, entry);
                }
              },
              itemBuilder: (_) => [
                const PopupMenuItem(
                  value: _PlanAction.edit,
                  child: Text('แก้ไข'),
                ),
                const PopupMenuItem(
                  value: _PlanAction.close,
                  child: Text('ปิดแผนตามวันที่'),
                ),
                const PopupMenuItem(
                  value: _PlanAction.delete,
                  child: Text('ลบแผน'),
                ),
              ],
            ),
            children: [
              for (final expense in entry.occurrences)
                ListTile(
                  title: Text(AppDateUtils.formatThaiDate(expense.date)),
                  subtitle: Text(
                    '${expense.terms.payer.label} · ${MoneyFormatter.format(expense.terms.amount)}',
                  ),
                  trailing: null,
                  dense: true,
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                OutlinedButton(
                  onPressed: _deleting
                      ? null
                      : () => _edit(month, data, entry: entry),
                  child: const Text('แก้ไขแผน'),
                ),
                TextButton(
                  onPressed: _deleting
                      ? null
                      : () => _edit(month, data, entry: entry, closing: true),
                  child: const Text('ปิดตามวันที่'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
