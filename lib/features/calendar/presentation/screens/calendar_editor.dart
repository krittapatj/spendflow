import 'package:spendflow/shared/widgets/flow_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:spendflow/core/database/app_database.dart';
import 'package:spendflow/core/utils/date_utils.dart';
import 'package:spendflow/features/calendar/data/calendar_repository.dart';
import 'package:spendflow/features/calendar/presentation/calendar_providers.dart';
import 'package:spendflow/features/expense/presentation/expense_tracking_providers.dart';
import 'package:spendflow/features/income/presentation/income_providers.dart';
import 'package:spendflow/features/reports/presentation/report_provider.dart';
import 'package:spendflow/shared/domain/value_objects/year_month.dart';

class CalendarEditor extends ConsumerStatefulWidget {
  final YearMonth month;
  final int? initialDay;

  const CalendarEditor({super.key, required this.month, this.initialDay});

  @override
  ConsumerState<CalendarEditor> createState() => _CalendarEditorState();
}

class _CalendarEditorState extends ConsumerState<CalendarEditor> {
  static const _weekdays = [
    'วันจันทร์',
    'วันอังคาร',
    'วันพุธ',
    'วันพฤหัสบดี',
    'วันศุกร์',
    'วันเสาร์',
    'วันอาทิตย์',
  ];

  late final Set<int> _days = {?widget.initialDay};
  bool _busy = false;
  String? _message;

  Future<void> _save(
    Future<void> Function(CalendarRepository) operation,
  ) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      await operation(ref.read(calendarRepositoryProvider));
      if (!mounted) return;
      ref.invalidate(expenseLedgerProvider(widget.month));
      ref.invalidate(incomeMonthProvider(widget.month));
      ref.invalidate(reportProvider);
      final saved = await ref.refresh(
        calendarMonthProvider(widget.month).future,
      );
      if (mounted) {
        setState(
          () => _message = saved.planId == null
              ? 'ไม่พบแผนของเดือนนี้'
              : 'บันทึกแล้ว',
        );
      }
    } catch (_) {
      if (mounted) {
        setState(() => _message = 'บันทึกไม่สำเร็จ กรุณาลองอีกครั้ง');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _selectRange() async {
    final range = await showDateRangePicker(
      context: context,
      firstDate: widget.month.firstDay,
      lastDate: widget.month.lastDay,
    );
    if (!mounted || range == null) return;
    setState(() {
      for (var day = range.start.day; day <= range.end.day; day++) {
        _days.add(day);
      }
    });
  }

  Future<void> _addType() async {
    final formKey = GlobalKey<FormState>();
    var name = '';
    var isWorkDay = false;
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          scrollable: true,
          title: const Text('เพิ่มประเภทวัน'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  decoration: const InputDecoration(labelText: 'ชื่อประเภทวัน'),
                  maxLength: 100,
                  onChanged: (value) => name = value.trim(),
                  validator: (_) => name.isEmpty || name.length > 100
                      ? 'ระบุชื่อประเภทวัน 1–100 ตัวอักษร'
                      : null,
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('นับเป็นวันทำงาน'),
                  value: isWorkDay,
                  onChanged: (value) => setDialogState(() => isWorkDay = value),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('ยกเลิก'),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.of(dialogContext).pop(true);
                }
              },
              child: const Text('เพิ่ม'),
            ),
          ],
        ),
      ),
    );
    if (!mounted || result != true) return;
    await _save(
      (repository) => repository.createDayType(name, isWorkDay: isWorkDay),
    );
  }

  List<DropdownMenuItem<int>> _items(List<DayTypeRow> types) => [
    for (final type in types)
      DropdownMenuItem(
        value: type.id,
        enabled: type.isActive,
        child: Text(type.name, overflow: TextOverflow.ellipsis),
      ),
  ];

  bool _weekly = false;
  int? _type;
  Widget _settings(CalendarMonth calendar, int planId) {
    final activeTypes = calendar.dayTypes
        .where((type) => type.isActive)
        .toList();
    final focusedDay = _days.length == 1 ? _days.single : null;
    final status = focusedDay == null
        ? null
        : calendar.typeFor(
            DateTime(widget.month.year, widget.month.month, focusedDay),
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          children: [
            for (final weekly in [false, true])
              ChoiceChip(
                label: Text(weekly ? 'ทั้งสัปดาห์' : 'เลือกวันที่'),
                selected: _weekly == weekly,
                onSelected: _busy
                    ? null
                    : (_) => setState(() => _weekly = weekly),
              ),
          ],
        ),
        flowGap,
        if (!_weekly)
          FlowColumns(
            FlowPanel('เลือกวันที่', [
              Text('เลือกวันที่ต้องการแก้ไข (${_days.length} วัน)'),
              if (status != null) Text('ประเภทปัจจุบัน: ${status.name}'),
              Wrap(
                spacing: 4,
                children: [
                  for (var day = 1; day <= widget.month.daysInMonth; day++)
                    FilterChip(
                      label: Text('$day'),
                      selected: _days.contains(day),
                      onSelected: _busy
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
            ]),
            FlowPanel('กำหนดประเภทวัน', [
              TextButton(
                onPressed: _busy ? null : _selectRange,
                child: const Text('เลือกช่วงวัน'),
              ),
              DropdownButton<int>(
                isExpanded: true,
                itemHeight: null,
                value: activeTypes.any((type) => type.id == _type)
                    ? _type
                    : null,
                hint: const Text('เลือกประเภทวัน'),
                items: _items(activeTypes),
                onChanged: _busy ? null : (id) => setState(() => _type = id),
              ),
              FilledButton(
                onPressed:
                    _busy ||
                        _days.isEmpty ||
                        !activeTypes.any((type) => type.id == _type)
                    ? null
                    : () => _save(
                        (repository) => repository.setDates(
                          planId: planId,
                          month: widget.month,
                          days: Set.of(_days),
                          typeId: _type,
                        ),
                      ),
                child: Text('บันทึก ${_days.length} วัน'),
              ),
              TextButton(
                onPressed: _busy || _days.isEmpty
                    ? null
                    : () => _save(
                        (repository) => repository.setDates(
                          planId: planId,
                          month: widget.month,
                          days: Set.of(_days),
                          typeId: null,
                        ),
                      ),
                child: const Text('คืนค่าตามรูปแบบสัปดาห์'),
              ),
            ]),
          )
        else
          FlowPanel('รูปแบบวันประจำสัปดาห์', [
            const Text('บันทึกทันทีเมื่อเลือกประเภทวัน'),
            for (
              var weekday = DateTime.monday;
              weekday <= DateTime.sunday;
              weekday++
            )
              _weekdayPicker(calendar, planId, weekday),
          ]),
        TextButton(
          onPressed: _busy ? null : _addType,
          child: const Text('เพิ่มประเภทวัน'),
        ),
      ],
    );
  }

  Widget _weekdayPicker(CalendarMonth calendar, int planId, int weekday) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(_weekdays[weekday - 1]),
        DropdownButton<int>(
          isExpanded: true,
          value: calendar.typeForWeekday(weekday)?.id,
          items: _items(calendar.dayTypes),
          onChanged: _busy
              ? null
              : (id) {
                  if (id != null) {
                    _save(
                      (repository) =>
                          repository.setWeekday(planId, weekday, id),
                    );
                  }
                },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final calendar = ref.watch(calendarMonthProvider(widget.month));
    return FlowEditor(
      title: Text(AppDateUtils.formatThaiMonth(widget.month)),
      content: SizedBox(
        width: double.infinity,
        child: calendar.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => TextButton(
            onPressed: () =>
                ref.invalidate(calendarMonthProvider(widget.month)),
            child: const Text('โหลดปฏิทินไม่สำเร็จ ลองอีกครั้ง'),
          ),
          data: (data) {
            final planId = data.planId;
            if (planId == null) {
              return const Text('สร้างแผนรายเดือนก่อนกำหนดประเภทวัน');
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_message case final message?)
                  Semantics(liveRegion: true, child: Text(message)),
                _settings(data, planId),
              ],
            );
          },
        ),
      ),
      actions: [
        if (calendar.value case CalendarMonth(planId: null))
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('ไปที่แผนรายเดือน'),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('ปิด'),
        ),
      ],
    );
  }
}
