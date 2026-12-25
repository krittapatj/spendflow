import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:spendflow/app/router/app_routes.dart';
import 'package:spendflow/core/utils/money_formatter.dart';
import 'package:spendflow/features/budget/presentation/budget_providers.dart';
import 'package:spendflow/features/expense/data/expense_tracking_repository.dart';
import 'package:spendflow/features/expense/presentation/expense_tracking_providers.dart';
import 'package:spendflow/features/expense/presentation/screens/record_editor.dart';
import 'package:spendflow/features/monthly_plan/presentation/widgets/monthly_plan_month_picker.dart';
import 'package:spendflow/core/clock/clock_provider.dart';
import 'package:spendflow/core/utils/date_utils.dart';
import 'package:spendflow/features/calendar/presentation/screens/calendar_editor.dart';
import 'package:spendflow/features/monthly_plan/presentation/providers/selected_month_provider.dart';
import 'package:spendflow/shared/domain/value_objects/year_month.dart';
import 'package:spendflow/features/settings/presentation/providers/settings_preferences_provider.dart';
import 'package:spendflow/shared/widgets/month_selector.dart';

class CalendarScreen extends ConsumerWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month = ref.watch(selectedMonthProvider);
    final notifier = ref.read(selectedMonthProvider.notifier);
    final today = ref.watch(appClockProvider).today();
    final sunday =
        ref.watch(appPreferencesProvider).value?.weekStartsSunday ?? false;

    return Scaffold(
      appBar: AppBar(title: const Text('ปฏิทิน')),
      body: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              children: [
                MonthSelector(
                  onPick: () async {
                    final next = await showDialog<YearMonth>(
                      context: context,
                      builder: (_) =>
                          MonthlyPlanMonthPicker(initialMonth: month),
                    );
                    if (context.mounted && next != null) {
                      notifier.selectMonth(next);
                    }
                  },
                  selectedMonth: month,
                  onPrevious: notifier.previousMonth,
                  onNext: notifier.nextMonth,
                  onCurrentMonth: notifier.goToCurrentMonth,
                ),
                const SizedBox(height: 6),
                _MonthGrid(
                  key: ValueKey(month),
                  month: month,
                  today: today,
                  startsSunday: sunday,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MonthGrid extends ConsumerStatefulWidget {
  final YearMonth month;
  final DateTime today;

  final bool startsSunday;

  const _MonthGrid({
    super.key,
    required this.month,
    required this.today,
    required this.startsSunday,
  });

  @override
  ConsumerState<_MonthGrid> createState() => _MonthGridState();
}

class _MonthGridState extends ConsumerState<_MonthGrid> {
  static const _weekdays = [
    ('จ.', 'วันจันทร์'),
    ('อ.', 'วันอังคาร'),
    ('พ.', 'วันพุธ'),
    ('พฤ.', 'วันพฤหัสบดี'),
    ('ศ.', 'วันศุกร์'),
    ('ส.', 'วันเสาร์'),
    ('อา.', 'วันอาทิตย์'),
  ];

  int? _selectedDay;

  Future<void> _openEditor() async {
    final openPlans = await showDialog<bool>(
      context: context,
      builder: (context) =>
          CalendarEditor(month: widget.month, initialDay: _selectedDay),
    );
    if (mounted && openPlans == true) context.push(AppRoutes.monthlyPlans);
  }

  @override
  Widget build(BuildContext context) {
    final month = widget.month;
    final ledger = ref.watch(expenseLedgerProvider(month));
    final byDay = <int, List<ExpenseLine>>{};
    for (final line in ledger.value?.lines ?? <ExpenseLine>[]) {
      (byDay[line.date.day] ??= []).add(line);
    }
    final selectedDay =
        _selectedDay ??
        (month.contains(widget.today)
            ? widget.today.day
            : byDay.keys.firstOrNull);
    final selected = byDay[selectedDay] ?? <ExpenseLine>[];
    final dateSelected = selectedDay == null
        ? null
        : DateTime(month.year, month.month, selectedDay);
    final editable =
        dateSelected != null && !dateSelected.isAfter(widget.today);
    final wide =
        MediaQuery.sizeOf(context).width >= 680 &&
        MediaQuery.sizeOf(context).height > 600;
    const waiting = Color(0xffdd8015);
    const done = Color(0xff00796b);
    final firstDay = widget.startsSunday ? DateTime.sunday : DateTime.monday;
    final firstColumn = (month.firstDay.weekday - firstDay) % 7;
    final headings = widget.startsSunday
        ? [_weekdays.last, ..._weekdays.take(6)]
        : _weekdays;
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            child: Column(
              children: [
                Row(
                  children: [
                    for (final (shortName, name) in headings)
                      Expanded(
                        child: Semantics(
                          label: name,
                          excludeSemantics: true,
                          child: Text(shortName, textAlign: TextAlign.center),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                GridView.builder(
                  padding: EdgeInsets.zero,
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    mainAxisExtent: wide
                        ? 62
                        : MediaQuery.textScalerOf(context).scale(14) > 18
                        ? 48
                        : 40,
                  ),
                  itemCount: firstColumn + month.daysInMonth,
                  itemBuilder: (context, index) {
                    final day = index - firstColumn + 1;
                    if (day < 1) return const SizedBox.shrink();

                    final date = DateTime(month.year, month.month, day);
                    final isToday = AppDateUtils.isSameDay(date, widget.today);
                    final isSelected = day == selectedDay;
                    final label = AppDateUtils.formatThaiDate(date);

                    final entries = byDay[day];
                    final future = date.isAfter(widget.today);
                    final pending =
                        entries?.any((e) => e.actual == null) ?? false;
                    final mark = entries != null && !future;
                    final status = future
                        ? 'อนาคต'
                        : !mark
                        ? ''
                        : pending
                        ? 'รอบันทึก'
                        : 'บันทึกแล้ว';
                    return Semantics(
                      label: '${isToday ? 'วันนี้ ' : ''}$label $status',
                      selected: isSelected,
                      child: Ink(
                        decoration: ShapeDecoration(
                          color: isSelected ? done : null,
                          shape: CircleBorder(
                            side: isToday
                                ? BorderSide(color: colors.primary)
                                : BorderSide.none,
                          ),
                        ),
                        child: InkWell(
                          key: ValueKey('calendar_day_$day'),
                          customBorder: const CircleBorder(),
                          onTap: () => setState(() => _selectedDay = day),
                          child: ExcludeSemantics(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Flexible(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      '$day',
                                      style: TextStyle(
                                        fontSize: wide ? 19 : 14,
                                        color: isSelected
                                            ? Colors.white
                                            : future
                                            ? const Color(0xff788797)
                                            : null,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: !mark
                                        ? Colors.transparent
                                        : isSelected
                                        ? Colors.white
                                        : pending
                                        ? waiting
                                        : done,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 4),
                const Wrap(
                  spacing: 12,
                  alignment: WrapAlignment.center,
                  children: [
                    Text(
                      '● บันทึกแล้ว',
                      style: TextStyle(color: done, fontSize: 12),
                    ),
                    Text(
                      '● รอบันทึก',
                      style: TextStyle(color: Color(0xffa65b06), fontSize: 12),
                    ),
                    Text(
                      'อนาคต',
                      style: TextStyle(color: Color(0xff71818c), fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        if (dateSelected != null)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        AppDateUtils.formatThaiDate(dateSelected),
                        key: const Key('calendar_selected_date'),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      if (editable && selected.isNotEmpty)
                        Text(
                          selected.any((e) => e.actual == null)
                              ? 'รอบันทึก'
                              : 'บันทึกแล้ว',
                          style: TextStyle(
                            color: selected.any((e) => e.actual == null)
                                ? const Color(0xffa65b06)
                                : done,
                          ),
                        ),
                    ],
                  ),
                  if (wide && selected.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        children: [
                          const Text('จ่ายแล้วในวันที่เลือก'),
                          Text(
                            MoneyFormatter.format(
                              summarizeExpenses(selected).recorded,
                            ),
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ],
                      ),
                    ),
                  if (ledger.isLoading)
                    const LinearProgressIndicator()
                  else if (ledger.hasError)
                    TextButton(
                      onPressed: () =>
                          ref.invalidate(expenseLedgerProvider(month)),
                      child: const Text('โหลดรายจ่ายอีกครั้ง'),
                    )
                  else if (ledger.value?.monthlyPlanId == null)
                    TextButton(
                      onPressed: () => context.push(AppRoutes.monthlyPlans),
                      child: const Text('ไปที่แผนรายเดือน'),
                    )
                  else ...[
                    for (final line in selected.take(4))
                      ExpenseActionRow(line: line, editable: editable),
                    if (!editable) const Text('บันทึกได้เมื่อถึงวันที่เลือก'),
                    if (editable)
                      OutlinedButton.icon(
                        onPressed: () =>
                            openExpenseEditor(context, dateSelected),
                        icon: const Icon(Icons.add),
                        label: const Text('เพิ่มรายจ่ายนอกแผน'),
                      ),
                  ],
                  TextButton.icon(
                    key: const Key('calendar_expenses'),
                    onPressed: () => context.push(
                      '${AppRoutes.dailyExpenses}?day=$selectedDay',
                    ),
                    icon: const Icon(Icons.receipt_long_outlined),
                    label: Text('รายจ่ายของวันที่เลือก (${selected.length}) ›'),
                  ),
                ],
              ),
            ),
          ),
        Center(
          child: TextButton.icon(
            onPressed: _openEditor,
            icon: const Icon(Icons.tune),
            label: const Text('กำหนดประเภทวัน'),
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}
