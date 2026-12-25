import 'package:spendflow/shared/widgets/flow_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendflow/core/database/app_database.dart';
import 'package:spendflow/core/errors/app_exception.dart';
import 'package:spendflow/core/utils/date_utils.dart';
import 'package:spendflow/features/income/domain/income_models.dart';
import 'package:spendflow/shared/domain/value_objects/money.dart';
import 'package:spendflow/shared/domain/value_objects/year_month.dart';

class IncomePlanEditor extends StatefulWidget {
  const IncomePlanEditor({
    super.key,
    required this.month,
    required this.dayTypes,
    required this.today,
    required this.onSave,
    this.initial,
  });

  final YearMonth month;
  final List<DayTypeRow> dayTypes;
  final DateTime today;
  final Future<void> Function(IncomeDraft) onSave;
  final IncomeDraft? initial;

  @override
  State<IncomePlanEditor> createState() => _IncomePlanEditorState();
}

class _IncomePlanEditorState extends State<IncomePlanEditor> {
  late IncomeKind _kind = widget.initial?.kind ?? IncomeKind.fixed;
  late DateTime? _due = widget.initial == null
      ? widget.month.lastDay
      : widget.initial!.dueDate;
  late bool _isFamilySupport = widget.initial?.isFamilySupport ?? false;
  late bool _allWorkdays = widget.initial?.eligibleDayTypeIds == null;
  late final Set<int> _selectedTypes = {...?widget.initial?.eligibleDayTypeIds};
  late String _title = widget.initial?.title ?? '';
  late String _amount = widget.initial?.amount.toDecimalString() ?? '';

  Future<void> _save() => widget.onSave(
    IncomeDraft(
      title: _title,
      kind: _kind,
      amount: Money.parse(_amount),
      dueDate: _due,
      eligibleDayTypeIds: _allWorkdays ? null : Set.of(_selectedTypes),
      isFamilySupport: _isFamilySupport,
    ),
  );

  @override
  Widget build(BuildContext context) {
    return _SaveDialog(
      title: widget.initial == null ? 'เพิ่มรายรับ' : 'แก้ไขรายรับ',
      onSave: _save,
      fields: (enabled) => [
        FlowColumns(
          FlowPanel('แหล่งที่มา', [
            flowGap,
            TextFormField(
              key: const Key('income_title'),
              enabled: enabled,
              initialValue: _title,
              decoration: const InputDecoration(labelText: 'ชื่อรายรับ'),
              onChanged: (value) => _title = value,
              validator: (value) {
                final length = value?.trim().length ?? 0;
                return length == 0 || length > 100
                    ? 'ระบุชื่อรายรับ 1–100 ตัวอักษร'
                    : null;
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<IncomeKind>(
              initialValue: _kind,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'ประเภทรายรับ'),
              items: [
                for (final kind in IncomeKind.values)
                  DropdownMenuItem(value: kind, child: Text(kind.label)),
              ],
              onChanged: enabled
                  ? (kind) {
                      if (kind == null) return;
                      setState(() {
                        _kind = kind;
                        if (kind != IncomeKind.daily) {
                          _due ??= widget.month.lastDay;
                        }
                      });
                    }
                  : null,
            ),
          ]),
          FlowPanel('จำนวนเงิน', [
            flowGap,
            _AmountField(
              enabled: enabled,
              initialValue: _amount,
              onChanged: (value) => _amount = value,
              label: _kind == IncomeKind.daily
                  ? 'จำนวนเงินต่อวัน (บาท)'
                  : 'จำนวนเงิน (บาท)',
            ),
            const SizedBox(height: 12),
            _DateField(
              label: 'วันคาดว่าจะรับเงิน',
              enabled: enabled,
              first: widget.month.firstDay,
              last: widget.month.lastDay,
              today: widget.today,
              date: _due,
              onChanged: (date) => setState(() => _due = date),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('เงินสนับสนุนจากครอบครัว'),
              value: _isFamilySupport,
              onChanged: enabled
                  ? (value) => setState(() => _isFamilySupport = value)
                  : null,
            ),
            if (_kind == IncomeKind.daily) ...[
              if (_due != null)
                TextButton(
                  onPressed: enabled ? () => setState(() => _due = null) : null,
                  child: const Text('ล้างวันคาดว่าจะรับเงิน'),
                ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('นับทุกประเภทที่เป็นวันทำงาน'),
                value: _allWorkdays,
                onChanged: enabled
                    ? (value) => setState(() => _allWorkdays = value)
                    : null,
              ),
              if (!_allWorkdays)
                for (final type in widget.dayTypes.where(
                  (type) => type.isActive || _selectedTypes.contains(type.id),
                ))
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(type.name),
                    value: _selectedTypes.contains(type.id),
                    onChanged: enabled
                        ? (value) {
                            setState(() {
                              if (value == true) {
                                _selectedTypes.add(type.id);
                              } else {
                                _selectedTypes.remove(type.id);
                              }
                            });
                          }
                        : null,
                  ),
            ],
          ]),
        ),
      ],
    );
  }
}

class IncomeReceiptEditor extends StatefulWidget {
  const IncomeReceiptEditor({
    super.key,
    required this.source,
    required this.expected,
    required this.today,
    required this.month,
    required this.onSave,
    this.initial,
  });

  final String source;
  final Money? expected;
  final DateTime today;
  final YearMonth month;
  final IncomeReceiptRow? initial;
  final Future<void> Function(Money amount, DateTime date) onSave;

  @override
  State<IncomeReceiptEditor> createState() => _IncomeReceiptEditorState();
}

class _IncomeReceiptEditorState extends State<IncomeReceiptEditor> {
  late DateTime _date = widget.initial != null
      ? DateTime.parse(widget.initial!.receivedDate)
      : widget.month.lastDay.isBefore(widget.today)
      ? widget.month.lastDay
      : widget.today;
  late String _amount = widget.initial == null
      ? ''
      : Money.fromSatang(widget.initial!.amountSatang).toDecimalString();

  @override
  Widget build(BuildContext context) {
    return _SaveDialog(
      title: widget.initial == null ? 'บันทึกยอดรับจริง' : 'แก้ไขยอดรับจริง',
      onSave: () => widget.onSave(Money.parse(_amount), _date),
      fields: (enabled) => [
        FlowColumns(
          FlowPanel('ยอดรับจริง', [
            Text(widget.source, style: Theme.of(context).textTheme.titleMedium),
            if (widget.expected case final expected?)
              FlowMetric('ตามแผนต่อครั้ง', expected),
            flowGap,
            _AmountField(
              enabled: enabled,
              initialValue: _amount,
              onChanged: (value) => setState(() => _amount = value),
              label: 'ยอดรับจริง (บาท)',
            ),
            if (widget.expected != null &&
                RegExp(r'^\d{1,8}(\.\d{1,2})?$').hasMatch(_amount.trim()))
              FlowMetric(
                'ส่วนต่างจากแผน',
                Money.parse(_amount) - widget.expected!,
              ),
          ]),
          FlowPanel('รายละเอียด', [
            _DateField(
              label: 'วันที่รับเงินจริง',
              enabled: enabled,
              first: DateTime(1),
              last: widget.today,
              today: widget.today,
              date: _date,
              onChanged: (date) => setState(() => _date = date),
            ),
          ]),
        ),
      ],
    );
  }
}

class _AmountField extends StatelessWidget {
  const _AmountField({
    required this.enabled,
    required this.initialValue,
    required this.onChanged,
    required this.label,
  });

  final bool enabled;
  final String initialValue;
  final ValueChanged<String> onChanged;
  final String label;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      key: const Key('income_amount'),
      enabled: enabled,
      initialValue: initialValue,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.titleLarge,
      decoration: InputDecoration(
        labelText: label,
        prefixText: '฿ ',
        fillColor: const Color(0xffeefaf7),
      ),
      onChanged: onChanged,
      validator: (value) {
        final amount = value?.trim() ?? '';
        if (!RegExp(r'^\d{1,8}(\.\d{1,2})?$').hasMatch(amount) ||
            !Money.parse(amount).isPositive) {
          return 'ระบุจำนวนเงิน 0.01–99,999,999.99 บาท';
        }
        return null;
      },
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField({
    required this.label,
    required this.enabled,
    required this.first,
    required this.last,
    required this.today,
    required this.date,
    required this.onChanged,
  });

  final String label;
  final bool enabled;
  final DateTime first;
  final DateTime last;
  final DateTime today;
  final DateTime? date;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) {
    final selected = date;
    final candidate = selected ?? today;
    final initial = candidate.isBefore(first)
        ? first
        : candidate.isAfter(last)
        ? last
        : candidate;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      subtitle: Text(
        selected == null
            ? 'เลือกวันที่'
            : AppDateUtils.formatThaiDate(selected),
      ),
      trailing: const Icon(Icons.calendar_month_outlined),
      onTap: enabled
          ? () async {
              final result = await showDatePicker(
                context: context,
                firstDate: first,
                lastDate: last,
                initialDate: initial,
                currentDate: today,
              );
              if (context.mounted && result != null) onChanged(result);
            }
          : null,
    );
  }
}

class _SaveDialog extends StatefulWidget {
  const _SaveDialog({
    required this.title,
    required this.fields,
    required this.onSave,
  });

  final String title;
  final List<Widget> Function(bool enabled) fields;
  final Future<void> Function() onSave;

  @override
  State<_SaveDialog> createState() => _SaveDialogState();
}

class _SaveDialogState extends State<_SaveDialog> {
  final _form = GlobalKey<FormState>();
  bool _saving = false;
  String? _error;

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.onSave();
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
    return PopScope(
      canPop: !_saving,
      child: FlowEditor(
        title: Text(widget.title),
        content: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ...widget.fields(!_saving),
              if (_error case final error?)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      error,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),

        actions: [
          TextButton(
            onPressed: _saving ? null : () => Navigator.of(context).pop(),
            child: const Text('ยกเลิก'),
          ),
          FilledButton(
            key: const Key('save_income'),
            onPressed: _saving ? null : _save,
            child: const Text('บันทึก'),
          ),
        ],
      ),
    );
  }
}
