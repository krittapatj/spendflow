import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendflow/core/errors/app_exception.dart';
import 'package:spendflow/core/utils/date_utils.dart';
import 'package:spendflow/core/utils/money_formatter.dart';
import 'package:spendflow/features/expense/data/expense_tracking_repository.dart';
import 'package:spendflow/features/expense/domain/expense_planner.dart';
import 'package:spendflow/features/expense/presentation/expense_tracking_providers.dart';
import 'package:spendflow/features/expense/presentation/screens/expense_plan_editor.dart';
import 'package:spendflow/features/monthly_plan/domain/entities/family_mode.dart';
import 'package:spendflow/features/reports/presentation/report_provider.dart';
import 'package:spendflow/shared/domain/value_objects/money.dart';
import 'package:spendflow/shared/domain/value_objects/year_month.dart';

Future<void> openExpenseEditor(
  BuildContext context,
  DateTime date, {
  ExpenseLine? line,
}) => Navigator.of(context, rootNavigator: true).push<void>(
  MaterialPageRoute(
    builder: (_) => _RecordEditor(date: date, line: line),
    fullscreenDialog: true,
  ),
);

class ExpenseActionRow extends StatelessWidget {
  const ExpenseActionRow({
    super.key,
    required this.line,
    required this.editable,
    this.onDelete,
  });
  final ExpenseLine line;
  final bool editable;
  final VoidCallback? onDelete;
  @override
  Widget build(BuildContext context) {
    final actual = line.actual;
    final planned = line.planned;
    final details = [
      line.category,
      line.payer.label,
      if (planned != null)
        'งบ ${MoneyFormatter.format(planned.terms.amount)}'
      else
        'นอกแผน',
      if (actual != null)
        actual.actualSatang == 0
            ? 'ไม่ได้ใช้เงิน'
            : 'จ่ายแล้ว ${MoneyFormatter.format(Money.fromSatang(actual.actualSatang))}',
      ?actual?.notes,
    ];
    void open() => openExpenseEditor(context, line.date, line: line);
    return InkWell(
      onTap: editable ? open : null,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: LayoutBuilder(
          builder: (context, c) {
            final narrow =
                c.maxWidth < 245 ||
                MediaQuery.textScalerOf(context).scale(14) > 18;
            final text = Row(
              children: [
                const CircleAvatar(
                  radius: 18,
                  backgroundColor: Color(0xffffefdb),
                  child: Icon(
                    Icons.receipt_long_outlined,
                    color: Color(0xffa2540a),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        line.name,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        details.join(' · '),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            );
            final actions = Wrap(
              alignment: WrapAlignment.end,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (editable)
                  OutlinedButton(
                    onPressed: open,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      minimumSize: const Size(0, 40),
                    ),
                    child: Text(actual == null ? 'บันทึกยอด' : 'แก้ไขยอด'),
                  ),
                if (onDelete != null)
                  IconButton(
                    tooltip: 'ลบรายจ่ายนอกแผน',
                    onPressed: onDelete,
                    icon: const Icon(Icons.delete_outline),
                  ),
              ],
            );
            return narrow
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [text, actions],
                  )
                : Row(
                    children: [
                      Expanded(child: text),
                      const SizedBox(width: 6),
                      actions,
                    ],
                  );
          },
        ),
      ),
    );
  }
}

class _RecordEditor extends ConsumerStatefulWidget {
  const _RecordEditor({required this.date, this.line});
  final DateTime date;
  final ExpenseLine? line;
  @override
  ConsumerState<_RecordEditor> createState() => _RecordEditorState();
}

class _RecordEditorState extends ConsumerState<_RecordEditor> {
  final _amount = TextEditingController(),
      _name = TextEditingController(),
      _category = TextEditingController(),
      _notes = TextEditingController();
  late ExpenseLine? line = widget.line;
  late bool outside = line?.planId == null;
  ExpensePayer payer = ExpensePayer.self;
  bool saving = false;
  String? error;
  Money? get value =>
      RegExp(r'^\d{1,8}(\.\d{1,2})?$').hasMatch(_amount.text.trim())
      ? Money.parse(_amount.text.trim())
      : null;
  @override
  void initState() {
    super.initState();
    _load(line);
  }

  void _load(ExpenseLine? item) {
    line = item;
    outside = item?.planId == null;
    final actual = item?.actual;
    _amount.text = actual == null
        ? ''
        : Money.fromSatang(actual.actualSatang).toDecimalString();
    _name.text = item?.name ?? '';
    _category.text = item?.category ?? '';
    _notes.text = actual?.notes ?? '';
    payer = item?.payer ?? ExpensePayer.self;
    error = null;
  }

  @override
  void dispose() {
    for (final c in [_amount, _name, _category, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _switch(bool next, List<ExpenseLine> choices) async {
    if (saving || next == outside || widget.line?.actual != null) return;
    if (_amount.text.isNotEmpty ||
        _notes.text.isNotEmpty ||
        (outside && (_name.text.isNotEmpty || _category.text.isNotEmpty))) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('เปลี่ยนประเภทรายจ่ายหรือไม่'),
          content: const Text('ข้อมูลที่ยังไม่ได้บันทึกจะถูกล้าง'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('ยกเลิก'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('เปลี่ยน'),
            ),
          ],
        ),
      );
      if (!mounted || ok != true) return;
    }
    if (next) {
      setState(() => _load(null));
      return;
    }
    final item = await showModalBottomSheet<ExpenseLine>(
      context: context,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            const ListTile(title: Text('เลือกรายการตามแผน')),
            for (final e in choices)
              ListTile(
                title: Text(e.name),
                subtitle: Text(e.category),
                onTap: () => Navigator.pop(ctx, e),
              ),
          ],
        ),
      ),
    );
    if (mounted && item != null) setState(() => _load(item));
  }

  Future<void> _save(ExpensePayer selectedPayer) async {
    final amount = value;
    if (saving || amount == null) return;
    setState(() {
      saving = true;
      error = null;
    });
    try {
      await ref
          .read(expenseTrackingRepositoryProvider)
          .save(
            date: widget.date,
            amount: amount,
            name: _name.text,
            category: _category.text,
            payer: selectedPayer,
            notes: _notes.text,
            planId: line?.planId,
            recordId: line?.actual?.id,
          );
      if (!mounted) return;
      ref.invalidate(expenseLedgerProvider(YearMonth.fromDate(widget.date)));
      ref.invalidate(reportProvider);
      Navigator.of(context).pop();
    } on AppException catch (e) {
      if (mounted) setState(() => error = e.message);
    } catch (_) {
      if (mounted) setState(() => error = 'บันทึกไม่สำเร็จ กรุณาลองอีกครั้ง');
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final amount = value;
    final plan = line?.planned;
    final difference = plan == null || amount == null
        ? null
        : plan.terms.amount - amount;
    final ledger = ref
        .watch(expenseLedgerProvider(YearMonth.fromDate(widget.date)))
        .value;
    final selfOnly =
        ledger?.familyHistory?.modeOn(widget.date) == FamilyMode.selfPaid &&
        line?.actual?.payer != ExpensePayer.family.name;
    final choices =
        ledger?.lines
            .where(
              (e) =>
                  e.planId != null &&
                  e.actual == null &&
                  AppDateUtils.isSameDay(e.date, widget.date),
            )
            .toList() ??
        [];
    final wide = MediaQuery.sizeOf(context).width >= 680;
    final locked = widget.line?.actual != null || saving;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;
    Widget field(String id, String title, TextEditingController c) =>
        TextFormField(
          key: Key(id),
          controller: c,
          enabled: !saving,
          decoration: InputDecoration(labelText: title),
          onChanged: (_) => setState(() {}),
        );
    Widget preset(String text, String number) => OutlinedButton(
      onPressed: saving
          ? null
          : () => setState(() {
              _amount.text = number;
            }),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 40),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        shape: const StadiumBorder(),
      ),
      child: Text(text),
    );
    return PopScope(
      canPop: !saving,
      child: Scaffold(
        appBar: keyboard && MediaQuery.sizeOf(context).height < 500
            ? null
            : AppBar(title: const Text('บันทึกรายจ่าย')),
        body: SafeArea(
          top: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.symmetric(
                        horizontal: wide ? 24 : 14,
                        vertical: 8,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            AppDateUtils.formatThaiDate(widget.date),
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          const SizedBox(height: 8),
                          DecoratedBox(
                            decoration: BoxDecoration(
                              color: const Color(0xffe6edee),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(4),
                              child: Row(
                                children: [
                                  for (final next in [false, true])
                                    Expanded(
                                      child: TextButton(
                                        style: TextButton.styleFrom(
                                          backgroundColor: outside == next
                                              ? Colors.white
                                              : Colors.transparent,
                                          foregroundColor: outside == next
                                              ? const Color(0xff00766a)
                                              : const Color(0xff56707a),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 4,
                                          ),
                                        ),
                                        onPressed: outside == next
                                            ? () {}
                                            : locked ||
                                                  (!next && choices.isEmpty)
                                            ? null
                                            : () => _switch(next, choices),
                                        child: Text(next ? 'นอกแผน' : 'ตามแผน'),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Card(
                            child: Padding(
                              padding: EdgeInsets.all(wide ? 24 : 12),
                              child: Column(
                                children: [
                                  const Text(
                                    'ยอดที่จ่ายจริง (บาท)',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  TextField(
                                    key: const Key('actual_expense_amount'),
                                    controller: _amount,
                                    enabled: !saving,
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                          decimal: true,
                                        ),
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: wide ? 40 : 28,
                                      fontWeight: FontWeight.bold,
                                      color: const Color(0xff064b4b),
                                    ),
                                    decoration: InputDecoration(
                                      prefixText: '฿ ',
                                      hintText: '0.00',
                                      filled: true,
                                      fillColor: const Color(0xfff1fbf8),
                                      contentPadding: const EdgeInsets.all(10),
                                      errorMaxLines: 3,
                                      errorText:
                                          _amount.text.isNotEmpty &&
                                              amount == null
                                          ? 'กรอกยอดไม่เกิน 8 หลัก ทศนิยมไม่เกิน 2 ตำแหน่ง'
                                          : null,
                                    ),
                                    onChanged: (_) => setState(() {}),
                                  ),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    alignment: WrapAlignment.center,
                                    spacing: 6,
                                    children: [
                                      preset('ไม่ได้ใช้เงิน', '0'),
                                      preset('฿50', '50'),
                                      preset('฿100', '100'),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          if (outside) ...[
                            field('actual_expense_name', 'ชื่อรายจ่าย', _name),
                            const SizedBox(height: 12),
                            field(
                              'actual_expense_category',
                              'หมวดหมู่',
                              _category,
                            ),
                            const SizedBox(height: 12),
                            DropdownButtonFormField<ExpensePayer>(
                              initialValue: selfOnly
                                  ? ExpensePayer.self
                                  : payer,
                              key: ValueKey((selfOnly, line?.actual?.id)),
                              isExpanded: true,
                              decoration: const InputDecoration(
                                labelText: 'ผู้ชำระ',
                              ),
                              items: [
                                for (final p in ExpensePayer.values)
                                  if (!selfOnly || p == ExpensePayer.self)
                                    DropdownMenuItem(
                                      value: p,
                                      child: Text(p.label),
                                    ),
                              ],
                              onChanged: saving || selfOnly
                                  ? null
                                  : (p) {
                                      if (p != null) setState(() => payer = p);
                                    },
                            ),
                          ] else
                            Card(
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _name.text,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium,
                                    ),
                                    Text('${_category.text} · ${payer.label}'),
                                    if (plan != null)
                                      Text(
                                        'งบ ${MoneyFormatter.format(plan.terms.amount)}',
                                      ),
                                    if (difference != null)
                                      Text(
                                        difference.isNegative
                                            ? 'เกินงบ ${MoneyFormatter.format(-difference)}'
                                            : 'เหลือ ${MoneyFormatter.format(difference)}',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: difference.isNegative
                                              ? const Color(0xffac4600)
                                              : const Color(0xff00766a),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          const SizedBox(height: 16),
                          field(
                            'actual_expense_notes',
                            'หมายเหตุ (ไม่บังคับ)',
                            _notes,
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (error != null)
                    Text(
                      error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        key: const Key('save_actual_expense'),
                        onPressed:
                            saving ||
                                amount == null ||
                                _name.text.trim().isEmpty ||
                                _category.text.trim().isEmpty
                            ? null
                            : () => _save(
                                outside && selfOnly ? ExpensePayer.self : payer,
                              ),
                        icon: const Icon(Icons.check),
                        label: Text(
                          amount == null
                              ? 'บันทึกยอดจริง'
                              : 'บันทึก ${MoneyFormatter.format(amount)}',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
