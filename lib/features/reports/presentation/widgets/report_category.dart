import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:spendflow/core/utils/date_utils.dart';
import 'package:spendflow/core/utils/money_formatter.dart';
import 'package:spendflow/features/budget/presentation/budget_providers.dart';
import 'package:spendflow/features/expense/data/expense_tracking_repository.dart';
import 'package:spendflow/features/expense/presentation/screens/expense_plan_editor.dart';
import 'package:spendflow/shared/domain/value_objects/money.dart';

class ReportCategory extends StatelessWidget {
  const ReportCategory(this.name, this.lines, {super.key});

  final String name;
  final List<ExpenseLine> lines;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ExpansionTile(
        title: Text(name),
        subtitle: Text(
          MoneyFormatter.format(summarizeExpenses(lines).recorded),
        ),
        children: [_Details(lines)],
      ),
    );
  }
}

// ExpansionTile only mounts this child when the category opens.
class _Details extends StatefulWidget {
  const _Details(this.lines);
  final List<ExpenseLine> lines;

  @override
  State<_Details> createState() => _DetailsState();
}

class _DetailsState extends State<_Details> {
  static const _pageSize = 20;
  int _start = 0;

  @override
  void didUpdateWidget(_Details oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_start >= widget.lines.length) _start = 0;
  }

  @override
  Widget build(BuildContext context) {
    final lines = widget.lines;
    final end = math.min(_start + _pageSize, lines.length);
    return Column(
      children: [
        if (lines.length > _pageSize)
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.center,
            children: [
              IconButton(
                tooltip: 'รายการก่อนหน้า',
                onPressed: _start == 0
                    ? null
                    : () => setState(() => _start -= _pageSize),
                icon: const Icon(Icons.chevron_left),
              ),
              Text('${_start + 1}–$end จาก ${lines.length}'),
              IconButton(
                tooltip: 'รายการถัดไป',
                onPressed: end == lines.length
                    ? null
                    : () => setState(() => _start = end),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
        for (final line in lines.getRange(_start, end))
          ListTile(
            title: Text('${line.name} · ${line.payer.label}'),
            subtitle: Text(
              [
                AppDateUtils.formatThaiDate(line.date),
                if (line.planned case final plan?)
                  'แผน ${MoneyFormatter.format(plan.terms.amount)}',
                if (line.actual case final actual?)
                  'จริง ${MoneyFormatter.format(Money.fromSatang(actual.actualSatang))}'
                else
                  'ยังไม่บันทึก',
                if (line.planned != null && line.actual != null)
                  'ต่าง ${MoneyFormatter.format(line.planned!.terms.amount - Money.fromSatang(line.actual!.actualSatang))}',
              ].join(' · '),
            ),
          ),
      ],
    );
  }
}
