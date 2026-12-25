import 'package:spendflow/shared/widgets/flow_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendflow/core/database/app_database.dart';
import 'package:spendflow/core/errors/app_exception.dart';
import 'package:spendflow/core/utils/date_utils.dart';
import 'package:spendflow/features/expense/data/expense_plan_repository.dart';
import 'package:spendflow/features/expense/domain/expense_planner.dart';
import 'package:spendflow/shared/domain/value_objects/money.dart';
import 'package:spendflow/shared/domain/value_objects/year_month.dart';

extension ExpenseKindLabel on ExpenseKind {
  String get label => switch (this) {
    ExpenseKind.fixed => 'รายจ่ายคงที่',
    ExpenseKind.budget => 'งบประมาณ',
    ExpenseKind.oneTime => 'รายจ่ายครั้งเดียว',
  };
}

extension ExpensePayerLabel on ExpensePayer {
  String get label => switch (this) {
    ExpensePayer.self => 'จ่ายเอง',
    ExpensePayer.family => 'ครอบครัวจ่าย',
  };
}

class ExpensePlanEditor extends StatefulWidget {
  const ExpensePlanEditor({
    super.key,
    required this.month,
    required this.today,
    required this.dayTypes,
    required this.categories,
    required this.onSave,
    this.entry,
    this.closing = false,
  });

  final YearMonth month;
  final DateTime today;
  final List<DayTypeRow> dayTypes;
  final List<String> categories;
  final ExpenseEntry? entry;
  final bool closing;
  final Future<void> Function(
    String name,
    String category,
    ExpensePlanVersion version,
  )
  onSave;

  @override
  State<ExpensePlanEditor> createState() => _ExpensePlanEditorState();
}

class _ExpensePlanEditorState extends State<ExpensePlanEditor> {
  static const _weekdays = ['จ.', 'อ.', 'พ.', 'พฤ.', 'ศ.', 'ส.', 'อา.'];
  final _form = GlobalKey<FormState>();
  late final TextEditingController _category = TextEditingController(
    text: widget.entry?.category,
  );
  late final ExpenseRule? _previous = widget.entry?.versions
      .where((version) => version.rule != null)
      .lastOrNull
      ?.rule;
  late String _name = widget.entry?.plan.name ?? '';
  late ExpenseKind _kind = _previous?.kind ?? ExpenseKind.budget;
  late DateTime _start = _previous?.startsOn ?? widget.month.firstDay;
  late DateTime _end = _previous?.endsOn ?? widget.month.lastDay;
  late DateTime _effective = widget.entry == null
      ? widget.month.firstDay
      : widget.today.isBefore(widget.month.firstDay)
      ? widget.month.firstDay
      : widget.today.isAfter(widget.month.lastDay)
      ? widget.month.lastDay
      : widget.today;
  late final Set<int> _days = {
    ..._previous?.weekdays ??
        {for (var day = DateTime.monday; day <= DateTime.sunday; day++) day},
  };
  late String _defaultAmount =
      _previous?.defaultTerms?.amount.toDecimalString() ?? '';
  late ExpensePayer _defaultPayer =
      _previous?.defaultTerms?.payer ?? ExpensePayer.self;
  late final Map<int, String> _amounts = {
    for (final item
        in (_previous?.termsByDayType ?? <int, ExpenseTerms>{}).entries)
      item.key: item.value.amount.toDecimalString(),
  };
  late final Map<int, ExpensePayer> _payers = {
    for (final item
        in (_previous?.termsByDayType ?? <int, ExpenseTerms>{}).entries)
      item.key: item.value.payer,
  };
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _category.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;

    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final overrideTerms = {
        for (final item in _amounts.entries)
          if (item.value.trim().isNotEmpty)
            item.key: (
              amount: Money.parse(item.value),
              payer: _payers[item.key] ?? _defaultPayer,
            ),
      };
      final rule = widget.closing
          ? null
          : ExpenseRule(
              kind: _kind,
              startsOn: _start,
              endsOn: _kind == ExpenseKind.oneTime ? _start : _end,
              defaultTerms: _defaultAmount.trim().isEmpty
                  ? null
                  : (amount: Money.parse(_defaultAmount), payer: _defaultPayer),
              termsByDayType: overrideTerms,
              weekdays: _kind == ExpenseKind.oneTime || _days.length == 7
                  ? null
                  : _days,
            );
      await widget.onSave(
        _name,
        _category.text,
        ExpensePlanVersion(effectiveFrom: _effective, rule: rule),
      );
      if (mounted) Navigator.of(context).pop();
    } on AppException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } on ArgumentError {
      if (mounted) {
        setState(
          () => _error =
              'ตรวจสอบช่วงวันที่ วันในสัปดาห์ และจำนวนเงินอย่างน้อยหนึ่งช่อง',
        );
      }
    } catch (_) {
      if (mounted) setState(() => _error = 'บันทึกไม่สำเร็จ กรุณาลองอีกครั้ง');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _date(String label, DateTime value, ValueChanged<DateTime> change) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      subtitle: Text(AppDateUtils.formatThaiDate(value)),
      trailing: const Icon(Icons.calendar_month_outlined),
      onTap: _saving
          ? null
          : () async {
              final selected = await showDatePicker(
                context: context,
                initialDate: value,
                currentDate: widget.today,
                firstDate: widget.month.firstDay,
                lastDate: widget.month.lastDay,
              );
              if (mounted && selected != null) setState(() => change(selected));
            },
    );
  }

  Widget _amount(
    String label,
    String text,
    ValueChanged<String> change, {
    Key? key,
  }) {
    return TextFormField(
      key: key,
      enabled: !_saving,
      initialValue: text,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(labelText: label),
      onChanged: change,
      validator: (value) {
        final amount = value?.trim() ?? '';
        return amount.isNotEmpty &&
                (!RegExp(r'^\d{1,8}(\.\d{1,2})?$').hasMatch(amount) ||
                    !Money.parse(amount).isPositive)
            ? 'ระบุจำนวนเงิน 0.01–99,999,999.99 บาท'
            : null;
      },
    );
  }

  Widget _payer(ExpensePayer value, ValueChanged<ExpensePayer> change) {
    return DropdownButtonFormField<ExpensePayer>(
      initialValue: value,
      isExpanded: true,
      decoration: const InputDecoration(labelText: 'ผู้ชำระ'),
      items: [
        for (final payer in ExpensePayer.values)
          DropdownMenuItem(value: payer, child: Text(payer.label)),
      ],
      onChanged: _saving
          ? null
          : (payer) {
              if (payer != null) setState(() => change(payer));
            },
    );
  }

  int get _count {
    var total = 0;
    for (
      var d = _start;
      !d.isAfter(_kind == ExpenseKind.oneTime ? _start : _end);
      d = DateTime(d.year, d.month, d.day + 1)
    ) {
      if (!d.isBefore(_effective) &&
          (_kind == ExpenseKind.oneTime || _days.contains(d.weekday))) {
        total++;
      }
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_saving,
      child: FlowEditor(
        title: Text(
          widget.closing
              ? 'ปิดแผนรายจ่าย'
              : widget.entry == null
              ? 'เพิ่มแผนรายจ่าย'
              : 'แก้ไขแผนรายจ่าย',
        ),
        content: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.closing)
                const Text('รายการก่อนวันที่มีผลจะยังอยู่ในแผนเดิม')
              else ...[
                FlowColumns(
                  FlowPanel('ข้อมูลแผน', [
                    TextFormField(
                      key: const Key('expense_plan_name'),
                      initialValue: _name,
                      enabled: !_saving,
                      decoration: const InputDecoration(
                        labelText: 'ชื่อรายจ่าย',
                      ),
                      onChanged: (value) => _name = value,
                      validator: _nameValidator,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      key: const Key('expense_plan_category'),
                      controller: _category,
                      enabled: !_saving,
                      decoration: InputDecoration(
                        labelText: 'หมวดหมู่',
                        suffixIcon: widget.categories.isEmpty
                            ? null
                            : PopupMenuButton<String>(
                                icon: const Icon(Icons.arrow_drop_down),
                                tooltip: 'เลือกหมวดหมู่ที่มีอยู่',
                                enabled: !_saving,
                                onSelected: (value) => _category.text = value,
                                itemBuilder: (_) => [
                                  for (final category in widget.categories)
                                    PopupMenuItem(
                                      value: category,
                                      child: Text(category),
                                    ),
                                ],
                              ),
                      ),
                      validator: _nameValidator,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<ExpenseKind>(
                      initialValue: _kind,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'ประเภทแผนรายจ่าย',
                      ),
                      items: [
                        for (final kind in ExpenseKind.values)
                          DropdownMenuItem(
                            value: kind,
                            child: Text(kind.label),
                          ),
                      ],
                      onChanged: _saving
                          ? null
                          : (kind) {
                              if (kind != null) setState(() => _kind = kind);
                            },
                    ),
                    _date(
                      _kind == ExpenseKind.oneTime ? 'วันที่จ่าย' : 'วันเริ่ม',
                      _start,
                      (value) {
                        _start = value;
                        if (_end.isBefore(value)) _end = value;
                      },
                    ),
                    if (_kind != ExpenseKind.oneTime) ...[
                      _date('วันสิ้นสุด', _end, (value) => _end = value),
                      const Text('วันที่ทำซ้ำประจำสัปดาห์'),
                      Wrap(
                        spacing: 4,
                        children: [
                          for (
                            var day = DateTime.monday;
                            day <= DateTime.sunday;
                            day++
                          )
                            FilterChip(
                              label: Text(_weekdays[day - 1]),
                              selected: _days.contains(day),
                              onSelected: _saving
                                  ? null
                                  : (selected) {
                                      setState(() {
                                        if (selected) {
                                          _days.add(day);
                                        } else {
                                          _days.remove(day);
                                        }
                                      });
                                    },
                            ),
                        ],
                      ),
                    ],
                  ]),
                  FlowPanel('ยอดและผู้จ่าย', [
                    flowGap,
                    _amount(
                      'จำนวนเงินเริ่มต้น (บาท)',
                      _defaultAmount,
                      (value) => setState(() => _defaultAmount = value),
                      key: const Key('expense_plan_amount'),
                    ),
                    _payer(_defaultPayer, (value) => _defaultPayer = value),
                    if (widget.dayTypes.isNotEmpty)
                      ExpansionTile(
                        title: const Text('กำหนดตามประเภทวัน'),
                        children: [
                          for (final type in widget.dayTypes)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(type.name),
                                  _amount(
                                    'จำนวนเงิน (บาท)',
                                    _amounts[type.id] ?? '',
                                    (value) => setState(
                                      () => _amounts[type.id] = value,
                                    ),
                                  ),
                                  _payer(
                                    _payers[type.id] ?? _defaultPayer,
                                    (value) => _payers[type.id] = value,
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    if (_amounts.values.every((v) => v.trim().isEmpty) &&
                        RegExp(r'^\d{1,8}(\.\d{1,2})?$')
                            .hasMatch(_defaultAmount.trim()))
                      FlowMetric(
                        'รวม $_count วัน',
                        Money.fromSatang(
                          _count * Money.parse(_defaultAmount).satang,
                        ),
                      )
                    else if (_amounts.values.any((v) => v.trim().isNotEmpty))
                      const Text('ยอดขึ้นกับประเภทวันในปฏิทิน'),
                  ]),
                ),
              ],
              _date('วันที่มีผล', _effective, (value) => _effective = value),
              if (_error case final error?)
                Text(
                  error,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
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
            key: const Key('save_expense_plan'),
            onPressed: _saving ? null : _save,
            child: const Text('บันทึก'),
          ),
        ],
      ),
    );
  }

  String? _nameValidator(String? text) {
    final length = text?.trim().length ?? 0;
    return length == 0 || length > 100 ? 'ระบุข้อความ 1–100 ตัวอักษร' : null;
  }
}
