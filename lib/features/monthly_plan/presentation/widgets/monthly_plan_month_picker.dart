import 'package:material_ui/material_ui.dart';

import 'package:spendflow/core/utils/date_utils.dart';
import 'package:spendflow/shared/domain/value_objects/year_month.dart';

class MonthlyPlanMonthPicker extends StatefulWidget {
  final YearMonth initialMonth;

  const MonthlyPlanMonthPicker({super.key, required this.initialMonth});

  @override
  State<MonthlyPlanMonthPicker> createState() => _MonthlyPlanMonthPickerState();
}

class _MonthlyPlanMonthPickerState extends State<MonthlyPlanMonthPicker> {
  static const _buddhistYearOffset = 543;
  final _formKey = GlobalKey<FormState>();
  late int _month = widget.initialMonth.month;
  late int _year = widget.initialMonth.year;

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();
    Navigator.of(context).pop(YearMonth(year: _year, month: _month));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: const Text('เลือกเดือนและปี'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<int>(
              initialValue: _month,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'เดือน'),
              items: [
                for (int month = 1; month <= 12; month++)
                  DropdownMenuItem(
                    value: month,
                    child: Text(AppDateUtils.thaiMonths[month - 1]),
                  ),
              ],
              onChanged: (month) {
                if (month != null) _month = month;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: widget.initialMonth.buddhistYear.toString(),
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(labelText: 'ปี พ.ศ.'),
              validator: (value) {
                final buddhistYear = int.tryParse(
                  value?.trim() ?? '',
                  radix: 10,
                );
                if (buddhistYear == null ||
                    buddhistYear <= _buddhistYearOffset ||
                    buddhistYear > 9999 + _buddhistYearOffset) {
                  return 'กรุณาระบุปี พ.ศ. ที่ถูกต้อง';
                }
                return null;
              },
              onSaved: (value) => _year =
                  int.parse(value!.trim(), radix: 10) - _buddhistYearOffset,
              onFieldSubmitted: (_) => _submit(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('ยกเลิก'),
        ),
        FilledButton(onPressed: _submit, child: const Text('เลือกเดือน')),
      ],
    );
  }
}
