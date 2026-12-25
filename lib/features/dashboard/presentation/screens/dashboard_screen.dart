import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:spendflow/app/router/app_routes.dart';
import 'package:spendflow/features/expense/presentation/screens/record_editor.dart';
import 'package:spendflow/features/monthly_plan/presentation/widgets/monthly_plan_month_picker.dart';
import 'package:spendflow/core/clock/clock_provider.dart';
import 'package:spendflow/core/constants/app_constants.dart';
import 'package:spendflow/core/utils/date_utils.dart';
import 'package:spendflow/core/utils/money_formatter.dart';
import 'package:spendflow/features/budget/presentation/budget_providers.dart';
import 'package:spendflow/features/dashboard/presentation/providers/dashboard_overview_provider.dart';
import 'package:spendflow/features/monthly_plan/presentation/providers/selected_month_provider.dart';
import 'package:spendflow/shared/domain/value_objects/money.dart';
import 'package:spendflow/shared/domain/value_objects/year_month.dart';
import 'package:spendflow/shared/widgets/empty_state.dart';
import 'package:spendflow/shared/widgets/error_state.dart';
import 'package:spendflow/shared/widgets/loading_indicator.dart';
import 'package:spendflow/shared/widgets/month_selector.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month = ref.watch(selectedMonthProvider);
    final notifier = ref.read(selectedMonthProvider.notifier);
    final overview = ref.watch(dashboardOverviewProvider(month));
    final today = ref.watch(appClockProvider).today();

    final wide =
        MediaQuery.sizeOf(context).width >= 700 &&
        MediaQuery.textScalerOf(context).scale(14) <= 20;
    final record = FilledButton.icon(
      key: const Key('dashboard_record_expense'),
      onPressed: () {
        final data = overview.value;
        if (data == null || !month.contains(today)) {
          context.push(AppRoutes.dailyExpenses);
          return;
        }
        final pending = data.budget.ledger.lines
            .where(
              (e) => AppDateUtils.isSameDay(e.date, today) && e.actual == null,
            )
            .toList();
        if (pending.length > 1) {
          context.push(AppRoutes.dailyExpenses);
        } else {
          openExpenseEditor(context, today, line: pending.firstOrNull);
        }
      },
      icon: const Icon(Icons.add),
      label: Text(
        month.contains(today) ? 'บันทึกรายจ่ายวันนี้' : 'บันทึกรายจ่าย',
      ),
    );
    final selector = MonthSelector(
      selectedMonth: month,
      onPrevious: notifier.previousMonth,
      onNext: notifier.nextMonth,
      onCurrentMonth: notifier.goToCurrentMonth,
      onPick: () async {
        final next = await showDialog<YearMonth>(
          context: context,
          builder: (_) => MonthlyPlanMonthPicker(initialMonth: month),
        );
        if (context.mounted && next != null) notifier.selectMonth(next);
      },
    );
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 14,
        title: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: const Color(0xff00766a),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.waves_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
            const SizedBox(width: 7),
            const Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(AppConstants.appName),
              ),
            ),
          ],
        ),
        actions: [
          if (wide) SizedBox(width: 330, child: selector),
          IconButton(
            key: const Key('open_monthly_plans'),
            onPressed: () => context.push(AppRoutes.monthlyPlans),
            tooltip: 'จัดการแผนรายเดือน',
            icon: const Icon(Icons.folder_open_outlined),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: SingleChildScrollView(
              key: const Key('dashboard_scroll'),
              padding: EdgeInsets.symmetric(
                horizontal: wide ? 26 : 14,
                vertical: 4,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!wide) selector,
                  if (wide)
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'ภาพรวมรายเดือน',
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                        ),
                        record,
                      ],
                    )
                  else if (overview.value == null)
                    Text(
                      'ภาพรวมรายเดือน',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  const SizedBox(height: 10),
                  ...overview.when(
                    loading: () => const [LoadingIndicator()],
                    error: (_, _) => [
                      ErrorState(
                        message: 'โหลดภาพรวมไม่สำเร็จ',
                        onRetry: () =>
                            ref.invalidate(dashboardOverviewProvider(month)),
                      ),
                    ],
                    data: (data) => data == null
                        ? [
                            EmptyState(
                              title: 'เดือนนี้ยังไม่มีแผนรายเดือน',
                              actionLabel: 'ไปที่แผนรายเดือน',
                              onAction: () =>
                                  context.push(AppRoutes.monthlyPlans),
                            ),
                            if (!wide) record,
                          ]
                        : _summary(context, month, today, data, wide, record),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        key: const Key('open_monthly_income'),
                        onPressed: () => context.push(AppRoutes.income),
                        icon: const Icon(Icons.payments_outlined),
                        label: const Text('จัดการรายรับรายเดือน'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => context.push(AppRoutes.expensePlans),
                        icon: const Icon(Icons.event_note_outlined),
                        label: const Text('แผนรายจ่าย'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _summary(
    BuildContext context,
    YearMonth month,
    DateTime today,
    DashboardOverview data,
    bool wide,
    Widget record,
  ) {
    final income = data.budget.income.totals;
    final expenses = data.budget.expenses;
    final lines = data.budget.ledger.lines;
    final current = month.contains(today);
    final day = current ? today : month.firstDay;
    final daily = summarizeExpenses(lines, date: day);
    final todayLines = lines
        .where((e) => AppDateUtils.isSameDay(day, e.date))
        .toList();
    final pending = lines
        .where((e) => e.actual == null && !e.date.isAfter(today))
        .map((e) => e.date)
        .toSet();
    final free = expenses.freeSpending(income.forecast);
    final family = data.family;
    void formula() {
      showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        builder: (ctx) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'วิธีคำนวณเงินอิสระ',
                  style: Theme.of(ctx).textTheme.titleLarge,
                ),
                _amount('รายรับคาดการณ์', income.forecast),
                _amount('หักยอดจ่ายจริง', expenses.recorded),
                _amount('หักงบที่กันไว้', expenses.reserved),
                const Divider(),
                _amount('เงินอิสระคาดการณ์', free),
                OutlinedButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    context.push(AppRoutes.budget);
                  },
                  child: const Text('ดูงบรายวัน ›'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final left = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _panel([
          _heading(
            context,
            current ? 'งบวันนี้' : 'งบรายวัน',
            'ดูรายวัน',
            () => context.push(AppRoutes.budget),
          ),
          if (current) ...[
            _amount('จ่ายแล้ว', daily.recorded),
            _amount('จากงบ', daily.planned),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                minHeight: 6,
                value: daily.planned.satang > 0
                    ? (daily.recorded.satang / daily.planned.satang).clamp(
                        0.0,
                        1.0,
                      )
                    : daily.recorded.isPositive
                    ? 1
                    : 0,
              ),
            ),
          ] else
            _amount('กันไว้ ยังไม่ได้จ่าย', expenses.reserved),
        ]),
        const SizedBox(height: 12),
        if (current) ...[
          _panel([
            _heading(
              context,
              'รายการวันนี้',
              'ดูทั้งหมด',
              () => context.push(AppRoutes.dailyExpenses),
            ),
            if (todayLines.isEmpty) const Text('วันนี้ยังไม่มีรายการ'),
            for (final e in todayLines.take(4))
              ExpenseActionRow(line: e, editable: true),
          ]),
          const SizedBox(height: 12),
        ],
        if (pending.isNotEmpty)
          _panel([
            _heading(
              context,
              'รอบันทึก ${pending.length} วัน',
              'ดูปฏิทิน',
              () => context.go(AppRoutes.calendar),
            ),
          ]),
        if (family != null) ...[
          const SizedBox(height: 12),
          _panel([
            _heading(
              context,
              'ครอบครัว',
              'ดูรายละเอียด',
              () => context.push(AppRoutes.family),
            ),
            _amount('คาดว่าจะต้องชำระ', family.forecast.due),
            _amount('ยอดค้างชำระ', family.remaining),
          ]),
        ],
      ],
    );
    final right = _panel([
      _heading(
        context,
        'สรุปเดือนนี้',
        'ดูรายงาน',
        () => context.go(AppRoutes.reports),
      ),
      _amount('รายรับคาดการณ์', income.forecast),
      _amount('รายรับสะสม', income.accrued),
      _amount('รายรับจริงในเดือน', income.received),
      const Divider(),
      _amount('รายจ่ายตามแผน', expenses.planned),
      _amount('รายจ่ายจริง', expenses.recorded),
      _amount('กันไว้ ยังไม่ได้จ่าย', expenses.reserved),
      _amount('เหลือตามแผน', expenses.baseline(income.forecast)),
      _amount('ประหยัด', expenses.saved),
      _amount('เกินงบ', expenses.overspent),
    ]);
    return [
      DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const LinearGradient(
            colors: [Color(0xff064b4b), Color(0xff037968)],
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            children: [
              Positioned.fill(child: CustomPaint(painter: const _River())),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  wide ? 26 : 16,
                  wide ? 22 : 12,
                  12,
                  12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'เงินใช้จ่ายอิสระคาดการณ์',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    FractionallySizedBox(
                      widthFactor: 0.73,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          MoneyFormatter.format(free),
                          key: const Key('dashboard_free_spending'),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: wide ? 46 : 30,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: formula,
                      style: TextButton.styleFrom(
                        backgroundColor: Colors.white.withAlpha(33),
                        foregroundColor: Colors.white,
                        minimumSize: const Size(0, 38),
                      ),
                      child: const Text('ดูวิธีคำนวณ  ›'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 12),
      if (!wide) ...[record, const SizedBox(height: 12)],
      if (wide)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: left),
            const SizedBox(width: 16),
            Expanded(child: right),
          ],
        )
      else ...[
        left,
        const SizedBox(height: 12),
        right,
      ],
    ];
  }

  Widget _panel(List<Widget> children) => Card(
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    ),
  );
  Widget _heading(
    BuildContext context,
    String label,
    String action,
    VoidCallback open,
  ) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      Text(label, style: Theme.of(context).textTheme.titleMedium),
      TextButton(
        onPressed: open,
        style: TextButton.styleFrom(
          minimumSize: const Size(0, 36),
          padding: const EdgeInsets.symmetric(horizontal: 4),
        ),
        child: Text('$action ›'),
      ),
    ],
  );
  Widget _amount(String title, Money amount) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Wrap(
      alignment: WrapAlignment.spaceBetween,
      spacing: 8,
      children: [
        Text(title),
        Text(
          MoneyFormatter.format(amount),
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ],
    ),
  );
}

class _River extends CustomPainter {
  const _River();
  @override
  void paint(Canvas canvas, Size size) {
    final scale = (size.width * .5 / 200).clamp(0.0, size.height / 150);
    canvas.translate(size.width - 200 * scale, size.height - 150 * scale);
    canvas.scale(scale);
    final paint = Paint();
    canvas.drawCircle(
      const Offset(145, 62),
      36,
      paint..color = const Color(0xffffd486),
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, 150)
        ..quadraticBezierTo(64, 118, 105, 77)
        ..quadraticBezierTo(149, 36, 200, 50)
        ..lineTo(200, 150)
        ..close(),
      paint..color = const Color(0xff52bf9c),
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, 150)
        ..quadraticBezierTo(40, 60, 120, 100)
        ..quadraticBezierTo(160, 110, 200, 72)
        ..lineTo(200, 150)
        ..close(),
      paint..color = const Color(0xff219481),
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, 150)
        ..quadraticBezierTo(52, 109, 138, 104)
        ..quadraticBezierTo(173, 99, 200, 77)
        ..lineTo(200, 150)
        ..close(),
      paint..color = const Color(0xff0b615c),
    );
    canvas.drawPath(
      Path()
        ..moveTo(25, 150)
        ..quadraticBezierTo(51, 129, 95, 124)
        ..quadraticBezierTo(133, 119, 108, 115)
        ..quadraticBezierTo(76, 107, 151, 101)
        ..quadraticBezierTo(99, 110, 131, 113)
        ..quadraticBezierTo(158, 119, 126, 126)
        ..quadraticBezierTo(74, 140, 65, 150)
        ..close(),
      paint..color = const Color(0xffa1e3cf),
    );
  }

  @override
  bool shouldRepaint(_River oldDelegate) => false;
}
