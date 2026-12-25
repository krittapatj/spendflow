import 'package:spendflow/shared/widgets/flow_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:spendflow/app/router/app_routes.dart';
import 'package:spendflow/core/clock/clock_provider.dart';
import 'package:spendflow/core/database/app_database.dart';
import 'package:spendflow/core/errors/app_exception.dart';
import 'package:spendflow/core/utils/date_utils.dart';
import 'package:spendflow/core/utils/money_formatter.dart';
import 'package:spendflow/features/income/data/income_repository.dart';
import 'package:spendflow/features/income/domain/income_models.dart';
import 'package:spendflow/features/income/presentation/income_editors.dart';
import 'package:spendflow/features/income/presentation/income_providers.dart';
import 'package:spendflow/features/reports/presentation/report_provider.dart';
import 'package:spendflow/features/monthly_plan/presentation/providers/selected_month_provider.dart';
import 'package:spendflow/shared/domain/value_objects/money.dart';
import 'package:spendflow/shared/domain/value_objects/year_month.dart';
import 'package:spendflow/shared/widgets/empty_state.dart';
import 'package:spendflow/shared/widgets/error_state.dart';
import 'package:spendflow/shared/widgets/loading_indicator.dart';
import 'package:spendflow/features/monthly_plan/presentation/widgets/plan_month_selector.dart';

enum _IncomeAction { edit, active, remove }

class IncomeScreen extends ConsumerStatefulWidget {
  const IncomeScreen({super.key});

  @override
  ConsumerState<IncomeScreen> createState() => _IncomeScreenState();
}

class _IncomeScreenState extends ConsumerState<IncomeScreen> {
  bool _saving = false;

  Future<void> _change(Future<void> Function(IncomeRepository) save) async {
    await save(ref.read(incomeRepositoryProvider));
    if (mounted) {
      ref.invalidate(incomeMonthProvider);
      ref.invalidate(reportProvider);
    }
  }

  Future<void> _editPlan(
    YearMonth month,
    IncomeMonth data, {
    IncomeEntry? entry,
  }) {
    final planId = data.planId!;
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => IncomePlanEditor(
        month: month,
        dayTypes: data.dayTypes,
        today: ref.read(appClockProvider).today(),
        initial: entry?.draft,
        onSave: (draft) => _change(
          (repository) => repository.savePlan(
            monthlyPlanId: planId,
            draft: draft,
            id: entry?.plan.id,
          ),
        ),
      ),
    );
  }

  Future<void> _editReceipt(
    YearMonth month,
    IncomeEntry entry, {
    IncomeReceiptRow? receipt,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => IncomeReceiptEditor(
        month: month,
        source: entry.plan.title,
        expected: entry.draft.kind == IncomeKind.daily
            ? null
            : entry.draft.amount,
        today: ref.read(appClockProvider).today(),
        initial: receipt,
        onSave: (amount, date) => _change(
          (repository) => repository.saveReceipt(
            planId: entry.plan.id,
            amount: amount,
            date: date,
            id: receipt?.id,
          ),
        ),
      ),
    );
  }

  Future<bool> _confirm(String title, String message) async {
    return await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text(title),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text('ยกเลิก'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: const Text('ลบ'),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<void> _runAction(
    Future<void> Function(IncomeRepository) action,
  ) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await _change(action);
    } on AppException catch (error) {
      if (mounted) _showMessage(error.message);
    } catch (_) {
      if (mounted) {
        _showMessage('บันทึกการเปลี่ยนแปลงไม่สำเร็จ กรุณาลองอีกครั้ง');
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _handlePlan(
    _IncomeAction action,
    YearMonth month,
    IncomeMonth data,
    IncomeEntry entry,
  ) async {
    final plan = entry.plan;
    switch (action) {
      case _IncomeAction.edit:
        await _editPlan(month, data, entry: entry);
      case _IncomeAction.active:
        await _runAction(
          (repository) => repository.setActive(plan.id, !plan.isActive),
        );
      case _IncomeAction.remove:
        final confirmed = await _confirm(
          'ลบรายรับ',
          'ต้องการลบ ${plan.title} หรือไม่',
        );
        if (mounted && confirmed) {
          await _runAction((repository) => repository.deletePlan(plan.id));
        }
    }
  }

  Future<void> _deleteReceipt(IncomeReceiptRow receipt) async {
    final confirmed = await _confirm(
      'ลบยอดรับจริง',
      'ต้องการลบยอดรับจริงรายการนี้หรือไม่',
    );
    if (mounted && confirmed) {
      await _runAction((repository) => repository.deleteReceipt(receipt.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final month = ref.watch(selectedMonthProvider);
    final state = ref.watch(incomeMonthProvider(month));

    return Scaffold(
      appBar: AppBar(
        title: const Text('รายรับรายเดือน'),
        leading: context.canPop()
            ? null
            : BackButton(onPressed: () => context.go(AppRoutes.dashboard)),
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
                      message: 'โหลดรายรับรายเดือนไม่สำเร็จ',
                      onRetry: () => ref.invalidate(incomeMonthProvider(month)),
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

  List<Widget> _body(YearMonth month, IncomeMonth data) {
    final totals = data.totals;
    return [
      if (data.planId != null) ...[
        FlowBanner(
          'รับจริงในเดือนนี้',
          totals.received,
          valueKey: const Key('income_received'),
        ),
        flowGap,
        FlowPanel('แผนรายรับ', [
          if (totals.forecast.isPositive)
            LinearProgressIndicator(
              value: (totals.received.satang / totals.forecast.satang).clamp(
                0.0,
                1.0,
              ),
              borderRadius: BorderRadius.circular(10),
              minHeight: 8,
            ),
          _totalRow('คาดการณ์', totals.forecast, 'income_forecast'),
          _totalRow('สะสมถึงวันนี้', totals.accrued, 'income_accrued'),
        ]),
      ],
      const SizedBox(height: 12),
      if (data.planId == null)
        EmptyState(
          icon: Icons.calendar_month_outlined,
          title: 'เดือนนี้ยังไม่มีแผนรายเดือน',
          actionLabel: 'ไปที่แผนรายเดือน',
          onAction: () => context.push(AppRoutes.monthlyPlans),
        )
      else ...[
        FilledButton.icon(
          key: const Key('add_income'),
          onPressed: _saving ? null : () => _editPlan(month, data),
          icon: const Icon(Icons.add),
          label: const Text('เพิ่มรายรับ'),
        ),
        if (data.entries.isEmpty)
          const EmptyState(
            title: 'ยังไม่มีรายการรายรับ',
            icon: Icons.payments_outlined,
          ),
        for (final entry in data.entries) ...[
          flowGap,
          _planCard(month, data, entry),
        ],
      ],
    ];
  }

  Widget _totalRow(String label, Money amount, String key) =>
      FlowMetric(label, amount, valueKey: ValueKey(key));

  Widget _planCard(YearMonth month, IncomeMonth data, IncomeEntry entry) {
    final plan = entry.plan;
    final draft = entry.draft;
    final suffix = draft.kind == IncomeKind.daily ? ' / วัน' : '';
    final dueDate = draft.dueDate;
    return FlowColumns(
      FlowPanel(plan.title, [
        Text(
          '${draft.kind.label} · ${MoneyFormatter.format(draft.amount)}$suffix',
        ),
        if (dueDate != null)
          Text('คาดว่าจะรับ ${AppDateUtils.formatThaiDate(dueDate)}'),
        if (!plan.isActive) const Text('ปิดรายการแล้ว'),
        flowGap,
        FilledButton.icon(
          key: ValueKey('add_income_receipt_${plan.id}'),
          onPressed: _saving ? null : () => _editReceipt(month, entry),
          icon: const Icon(Icons.add),
          label: const Text('บันทึกยอดรับจริง'),
        ),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            TextButton(
              onPressed: _saving
                  ? null
                  : () => _editPlan(month, data, entry: entry),
              child: const Text('แก้ไขแผน'),
            ),
            PopupMenuButton<_IncomeAction>(
              enabled: !_saving,
              tooltip: 'จัดการรายรับ',
              onSelected: (action) => _handlePlan(action, month, data, entry),
              itemBuilder: (_) => [
                const PopupMenuItem(
                  value: _IncomeAction.edit,
                  child: Text('แก้ไข'),
                ),
                PopupMenuItem(
                  value: _IncomeAction.active,
                  child: Text(plan.isActive ? 'ปิดรายการ' : 'เปิดรายการ'),
                ),
                const PopupMenuItem(
                  value: _IncomeAction.remove,
                  child: Text('ลบรายรับ'),
                ),
              ],
            ),
          ],
        ),
      ], key: ValueKey('income_plan_${plan.id}')),
      FlowPanel('ประวัติรับเงินจริง', [
        if (entry.receipts.isEmpty)
          const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: Text('ยังไม่มียอดรับจริง'),
          ),
        for (final receipt in entry.receipts)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              MoneyFormatter.format(Money.fromSatang(receipt.amountSatang)),
            ),
            subtitle: Text(
              AppDateUtils.formatThaiDate(DateTime.parse(receipt.receivedDate)),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'แก้ไขยอดรับจริง',
                  onPressed: _saving
                      ? null
                      : () => _editReceipt(month, entry, receipt: receipt),
                  icon: const Icon(Icons.edit_outlined),
                ),
                IconButton(
                  tooltip: 'ลบยอดรับจริง',
                  onPressed: _saving ? null : () => _deleteReceipt(receipt),
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
          ),
      ]),
    );
  }
}
