import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:spendflow/app/router/app_routes.dart';
import 'package:spendflow/core/clock/clock_provider.dart';
import 'package:spendflow/core/errors/app_exception.dart';
import 'package:spendflow/core/utils/date_utils.dart';
import 'package:spendflow/core/utils/money_formatter.dart';
import 'package:spendflow/features/expense/data/expense_tracking_repository.dart';
import 'package:spendflow/features/expense/domain/expense_planner.dart';
import 'package:spendflow/features/expense/presentation/expense_tracking_providers.dart';
import 'package:spendflow/features/reports/presentation/report_provider.dart';
import 'package:spendflow/features/expense/presentation/screens/expense_plan_editor.dart';
import 'package:spendflow/features/monthly_plan/presentation/providers/selected_month_provider.dart';
import 'package:spendflow/shared/domain/value_objects/money.dart';
import 'package:spendflow/shared/domain/value_objects/year_month.dart';
import 'package:spendflow/shared/widgets/empty_state.dart';
import 'package:spendflow/shared/widgets/error_state.dart';
import 'package:spendflow/shared/widgets/loading_indicator.dart';

class DailyExpensesScreen extends ConsumerStatefulWidget {
  const DailyExpensesScreen({super.key});

  @override
  ConsumerState<DailyExpensesScreen> createState() =>
      _DailyExpensesScreenState();
}

class _DailyExpensesScreenState extends ConsumerState<DailyExpensesScreen> {
  late DateTime _selected = _initialDate();

  DateTime _initialDate() {
    final month = ref.read(selectedMonthProvider);
    final today = ref.read(appClockProvider).today();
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

  Future<void> _edit(YearMonth month, {ExpenseLine? line}) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _RecordEditor(
        line: line,
        onSave: (amount, name, category, payer, notes) async {
          await ref
              .read(expenseTrackingRepositoryProvider)
              .save(
                date: _selected,
                amount: amount,
                name: name,
                category: category,
                payer: payer,
                notes: notes,
                planId: line?.planId,
                recordId: line?.actual?.id,
              );
          if (mounted) {
            ref.invalidate(expenseLedgerProvider(month));
            ref.invalidate(reportProvider);
          }
        },
      ),
    );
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
            constraints: const BoxConstraints(maxWidth: 680),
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
    return [
      if (editable)
        FilledButton.icon(
          key: const Key('add_unplanned_expense'),
          onPressed: () => _edit(month),
          icon: const Icon(Icons.add),
          label: const Text('เพิ่มรายจ่ายนอกแผน'),
        ),
      if (lines.isEmpty) const EmptyState(title: 'วันนี้ไม่มีรายการรายจ่าย'),
      for (final line in lines) _lineCard(line, month, editable),
    ];
  }

  Widget _lineCard(ExpenseLine line, YearMonth month, bool editable) {
    final actual = line.actual;
    final planned = line.planned;
    final status = actual == null
        ? editable
              ? 'ยังไม่บันทึก'
              : 'ตามแผน'
        : actual.actualSatang == 0
        ? 'ไม่ได้ใช้เงิน'
        : MoneyFormatter.format(Money.fromSatang(actual.actualSatang));
    final canDelete =
        editable && actual != null && actual.expensePlanId == null;
    return Card(
      child: ListTile(
        title: Text(line.name),
        subtitle: Text(
          [
            line.category,
            line.payer.label,
            if (planned == null)
              'นอกแผน'
            else
              'งบ ${MoneyFormatter.format(planned.terms.amount)}',
            ?actual?.notes,
            if (canDelete) status,
          ].join(' · '),
        ),
        trailing: canDelete
            ? IconButton(
                tooltip: 'ลบรายจ่ายนอกแผน',
                onPressed: () => _delete(month, line),
                icon: const Icon(Icons.delete_outline),
              )
            : Text(status),
        onTap: editable ? () => _edit(month, line: line) : null,
      ),
    );
  }
}

class _RecordEditor extends StatefulWidget {
  const _RecordEditor({this.line, required this.onSave});
  final ExpenseLine? line;
  final Future<void> Function(Money, String, String, ExpensePayer, String)
  onSave;

  @override
  State<_RecordEditor> createState() => _RecordEditorState();
}

class _RecordEditorState extends State<_RecordEditor> {
  final _form = GlobalKey<FormState>();
  late String _name = widget.line?.name ?? '';
  late String _category = widget.line?.category ?? '';
  late String _notes = widget.line?.actual?.notes ?? '';
  late ExpensePayer _payer = widget.line?.payer ?? ExpensePayer.self;
  late final _amount = TextEditingController(
    text: widget.line?.actual == null
        ? ''
        : Money.fromSatang(widget.line!.actual!.actualSatang).toDecimalString(),
  );
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.onSave(
        Money.parse(_amount.text),
        _name,
        _category,
        _payer,
        _notes,
      );
      if (mounted) Navigator.of(context).pop();
    } on AppException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'บันทึกไม่สำเร็จ กรุณาลองอีกครั้ง');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final outside = widget.line?.planId == null;
    return PopScope(
      canPop: !_saving,
      child: AlertDialog(
        title: Text(widget.line?.name ?? 'เพิ่มรายจ่ายนอกแผน'),
        scrollable: true,
        content: SizedBox(
          width: 440,
          child: Form(
            key: _form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (outside) ...[
                  TextFormField(
                    key: const Key('actual_expense_name'),
                    initialValue: _name,
                    enabled: !_saving,
                    decoration: const InputDecoration(labelText: 'ชื่อรายจ่าย'),
                    onChanged: (value) => _name = value,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const Key('actual_expense_category'),
                    initialValue: _category,
                    enabled: !_saving,
                    decoration: const InputDecoration(labelText: 'หมวดหมู่'),
                    onChanged: (value) => _category = value,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<ExpensePayer>(
                    initialValue: _payer,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'ผู้ชำระ'),
                    items: [
                      for (final payer in ExpensePayer.values)
                        DropdownMenuItem(
                          value: payer,
                          child: Text(payer.label),
                        ),
                    ],
                    onChanged: _saving
                        ? null
                        : (payer) {
                            if (payer != null) setState(() => _payer = payer);
                          },
                  ),
                  const SizedBox(height: 12),
                ],
                TextFormField(
                  key: const Key('actual_expense_amount'),
                  controller: _amount,
                  enabled: !_saving,
                  decoration: const InputDecoration(labelText: 'ยอดจริง (บาท)'),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: (value) =>
                      !RegExp(r'^\d{1,8}(\.\d{1,2})?$')
                          .hasMatch(value?.trim() ?? '')
                      ? 'กรอกยอดจริงหรือเลือกไม่ได้ใช้เงิน'
                      : null,
                ),
                TextButton(
                  onPressed: _saving ? null : () => _amount.text = '0',
                  child: const Text('ไม่ได้ใช้เงิน (0 บาท)'),
                ),
                TextFormField(
                  initialValue: _notes,
                  enabled: !_saving,
                  maxLength: 500,
                  decoration: const InputDecoration(labelText: 'หมายเหตุ'),
                  onChanged: (value) => _notes = value,
                ),
                if (_error case final error?)
                  Text(
                    error,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: _saving ? null : () => Navigator.of(context).pop(),
            child: const Text('ยกเลิก'),
          ),
          FilledButton(
            key: const Key('save_actual_expense'),
            onPressed: _saving ? null : _save,
            child: const Text('บันทึกยอดจริง'),
          ),
        ],
      ),
    );
  }
}
