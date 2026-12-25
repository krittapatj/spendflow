import 'package:spendflow/shared/widgets/flow_ui.dart';

import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendflow/core/clock/clock_provider.dart';
import 'package:spendflow/core/utils/date_utils.dart';
import 'package:spendflow/core/utils/money_formatter.dart';
import 'package:spendflow/features/budget/presentation/budget_providers.dart';
import 'package:spendflow/features/expense/presentation/screens/expense_plan_editor.dart';
import 'package:spendflow/features/monthly_plan/presentation/providers/selected_month_provider.dart';
import 'package:spendflow/features/reports/data/report_repository.dart';
import 'package:spendflow/features/reports/presentation/report_provider.dart';
import 'package:spendflow/features/settings/presentation/providers/settings_preferences_provider.dart';
import 'package:spendflow/shared/domain/value_objects/money.dart';
import 'package:spendflow/shared/widgets/empty_state.dart';
import 'package:spendflow/shared/widgets/error_state.dart';
import 'package:spendflow/shared/widgets/loading_indicator.dart';
import 'package:spendflow/features/monthly_plan/presentation/widgets/plan_month_selector.dart';

enum _ReportMode {
  day('วัน'),
  week('สัปดาห์'),
  month('เดือน'),
  custom('ระบุช่วง');

  const _ReportMode(this.label);
  final String label;
}

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  static final _first = DateTime(1);
  static final _last = DateTime(9999, 12, 31);
  _ReportMode _mode = _ReportMode.month;
  DateTimeRange? _custom;

  Future<void> _choose(_ReportMode? mode, DateTime currentDate) async {
    if (mode == null) return;
    if (mode != _ReportMode.custom) {
      setState(() => _mode = mode);
      return;
    }
    final range = await showDateRangePicker(
      context: context,
      firstDate: _first,
      lastDate: _last,
      initialDateRange: _custom,
      currentDate: currentDate,
    );
    if (mounted && range != null) {
      setState(() {
        _mode = mode;
        _custom = range;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final month = ref.watch(selectedMonthProvider);
    final today = ref.watch(appClockProvider).today();
    final day = month.contains(today) ? today : month.firstDay;
    final sundayFirst =
        ref.watch(appPreferencesProvider).value?.weekStartsSunday ?? false;
    final firstWeekday = sundayFirst ? DateTime.sunday : DateTime.monday;
    final weekStart = DateTime(
      day.year,
      day.month,
      day.day - (day.weekday - firstWeekday) % 7,
    );
    final weekEnd = DateTime(
      weekStart.year,
      weekStart.month,
      weekStart.day + 6,
    );
    final range = switch (_mode) {
      _ReportMode.day => (start: day, end: day),
      _ReportMode.week => (
        start: weekStart.isBefore(_first) ? _first : weekStart,
        end: weekEnd.isAfter(_last) ? _last : weekEnd,
      ),
      _ReportMode.month => (start: month.firstDay, end: month.lastDay),
      _ReportMode.custom => (start: _custom!.start, end: _custom!.end),
    };
    final state = ref.watch(reportProvider(range));
    return Scaffold(
      appBar: AppBar(title: const Text('รายงาน')),
      body: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (_mode != _ReportMode.custom) const PlanMonthSelector(),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 5,
                  runSpacing: 4,
                  children: [
                    for (final mode in _ReportMode.values)
                      ChoiceChip(
                        label: Text(mode.label),
                        showCheckmark: false,
                        selected: _mode == mode,
                        onSelected: (_) => _choose(mode, today),
                      ),
                  ],
                ),
                flowGap,
                Text(
                  '${AppDateUtils.formatThaiDate(range.start)} – ${AppDateUtils.formatThaiDate(range.end)}',
                ),
                if (_mode == _ReportMode.custom)
                  TextButton(
                    onPressed: () => _choose(_ReportMode.custom, today),
                    child: const Text('เปลี่ยนช่วงวันที่'),
                  ),
                flowGap,
                ...state.when(
                  loading: () => const [LoadingIndicator()],
                  error: (_, _) => [
                    ErrorState(
                      message: 'โหลดรายงานไม่สำเร็จ',
                      onRetry: () => ref.invalidate(reportProvider(range)),
                    ),
                  ],
                  data: (data) =>
                      data == null ||
                          (data.lines.isEmpty && data.incomeByMonth.isEmpty)
                      ? const [EmptyState(title: 'ยังไม่มีข้อมูลรายงาน')]
                      : _result(data),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _result(ReportData data) {
    final expenses = data.expenses;
    final maxAmount = math.max(
      1,
      math.max(expenses.planned.satang, expenses.recorded.satang),
    );
    final categories = data.lines.map((line) => line.category).toSet().toList()
      ..sort();
    return [
      FlowBanner(
        'รายจ่ายจริง',
        expenses.recorded,
        caption: 'นอกแผน ${MoneyFormatter.format(expenses.unplanned)}',
      ),
      flowGap,
      FlowColumns(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FlowPanel('รายจ่ายในช่วงนี้', [
              _bar('รายจ่ายตามแผน', expenses.planned, maxAmount),
              _bar('รายจ่ายจริง', expenses.recorded, maxAmount),
              _amount('กันไว้ ยังไม่ได้จ่าย', expenses.reserved),
              _amount('ประหยัด', expenses.saved),
              _amount('เกินงบ', expenses.overspent),
            ]),
            flowGap,
            FlowPanel('แยกตามผู้จ่าย', [
              _amount('จ่ายเองตามแผน', expenses.plannedSelf),
              _amount('ครอบครัวจ่ายตามแผน', expenses.plannedFamily),
              for (final payer in data.lines.map((line) => line.payer).toSet())
                _amount(
                  'ยอดจริง · ${payer.label}',
                  summarizeExpenses(
                    data.lines.where((line) => line.payer == payer),
                  ).recorded,
                ),
            ]),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final item in data.incomeByMonth.entries) ...[
              FlowPanel(
                'รายรับเต็มเดือน ${AppDateUtils.formatThaiMonth(item.key)}',
                [
                  _amount('รายรับคาดการณ์', item.value.forecast),
                  _amount('รายรับสะสม', item.value.accrued),
                  _amount('รายรับจริง', item.value.received),
                ],
              ),
              flowGap,
            ],
            if (categories.isNotEmpty)
              Text(
                'รายการตามหมวดหมู่',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            for (final category in categories)
              Card(
                child: ExpansionTile(
                  title: Text(category),
                  subtitle: Text(
                    MoneyFormatter.format(
                      summarizeExpenses(
                        data.lines.where((line) => line.category == category),
                      ).recorded,
                    ),
                  ),
                  children: [
                    for (final line in data.lines.where(
                      (line) => line.category == category,
                    ))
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
                ),
              ),
          ],
        ),
      ),
    ];
  }

  Widget _amount(String label, Money money) => FlowMetric(label, money);

  Widget _bar(String label, Money money, int maxAmount) => ListTile(
    title: Text('$label · ${MoneyFormatter.format(money)}'),
    subtitle: ExcludeSemantics(
      child: LinearProgressIndicator(value: money.satang / maxAmount),
    ),
  );
}
