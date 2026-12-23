import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:spendflow/app/router/app_routes.dart';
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
            constraints: const BoxConstraints(maxWidth: 620),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                MonthSelector(
                  selectedMonth: month,
                  onPrevious: notifier.previousMonth,
                  onNext: notifier.nextMonth,
                  onCurrentMonth: notifier.goToCurrentMonth,
                ),
                const SizedBox(height: 12),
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

class _MonthGrid extends StatefulWidget {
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
  State<_MonthGrid> createState() => _MonthGridState();
}

class _MonthGridState extends State<_MonthGrid> {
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
    final selectedDay = _selectedDay;
    final firstDay = widget.startsSunday ? DateTime.sunday : DateTime.monday;
    final firstColumn = (month.firstDay.weekday - firstDay) % 7;
    final headings = widget.startsSunday
        ? [_weekdays.last, ..._weekdays.take(6)]
        : _weekdays;
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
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
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisExtent: 48,
          ),
          itemCount: firstColumn + month.daysInMonth,
          itemBuilder: (context, index) {
            final day = index - firstColumn + 1;
            if (day < 1) return const SizedBox.shrink();

            final date = DateTime(month.year, month.month, day);
            final isToday = AppDateUtils.isSameDay(date, widget.today);
            final isSelected = day == selectedDay;
            final label = AppDateUtils.formatThaiDate(date);

            return Semantics(
              label: isToday ? 'วันนี้ $label' : label,
              selected: isSelected,
              child: Ink(
                decoration: ShapeDecoration(
                  color: isSelected ? colors.primaryContainer : null,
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
                  child: Center(child: ExcludeSemantics(child: Text('$day'))),
                ),
              ),
            );
          },
        ),
        if (selectedDay != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              AppDateUtils.formatThaiDate(
                DateTime(month.year, month.month, selectedDay),
              ),
              key: const Key('calendar_selected_date'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        const SizedBox(height: 8),
        FilledButton.tonal(
          onPressed: _openEditor,
          child: const Text('กำหนดประเภทวัน'),
        ),
      ],
    );
  }
}
