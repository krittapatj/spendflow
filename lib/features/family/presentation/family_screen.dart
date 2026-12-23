import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendflow/app/router/app_routes.dart';
import 'package:spendflow/core/clock/clock_provider.dart';
import 'package:spendflow/core/errors/app_exception.dart';
import 'package:spendflow/core/utils/date_utils.dart';
import 'package:spendflow/core/utils/money_formatter.dart';
import 'package:spendflow/features/expense/presentation/expense_tracking_providers.dart';
import 'package:spendflow/features/family/data/family_repository.dart';
import 'package:spendflow/features/family/presentation/family_providers.dart';
import 'package:spendflow/features/monthly_plan/domain/entities/family_mode.dart';
import 'package:spendflow/features/monthly_plan/presentation/providers/selected_month_provider.dart';
import 'package:spendflow/shared/domain/value_objects/money.dart';
import 'package:spendflow/shared/domain/value_objects/year_month.dart';
import 'package:spendflow/shared/widgets/empty_state.dart';
import 'package:spendflow/shared/widgets/error_state.dart';
import 'package:spendflow/shared/widgets/loading_indicator.dart';
import 'package:spendflow/shared/widgets/month_selector.dart';

class FamilyScreen extends ConsumerWidget {
  const FamilyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month = ref.watch(selectedMonthProvider);
    final notifier = ref.read(selectedMonthProvider.notifier);
    final today = ref.watch(appClockProvider).today();
    final state = ref.watch(familyMonthProvider(month));
    return Scaffold(
      appBar: AppBar(
        title: const Text('ชำระเงินกับครอบครัว'),
        leading: context.canPop()
            ? null
            : BackButton(onPressed: () => context.go(AppRoutes.expenses)),
      ),
      body: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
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
                ...state.when(
                  loading: () => const [LoadingIndicator()],
                  error: (_, _) => [
                    ErrorState(
                      message: 'โหลดข้อมูลครอบครัวไม่สำเร็จ',
                      onRetry: () => ref.invalidate(familyMonthProvider(month)),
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
                        ]
                      : _summary(context, ref, month, today, data),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _summary(
    BuildContext context,
    WidgetRef ref,
    YearMonth month,
    DateTime today,
    FamilyMonth data,
  ) {
    final referenceDay = month.contains(today)
        ? today
        : today.isBefore(month.firstDay)
        ? month.firstDay
        : month.lastDay;

    Future<void> openEditor({required bool payment}) {
      return showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => _FamilyEditor(
          month: month,
          today: today,
          payment: payment,
          initial: data.history.modeOn(referenceDay),
          onSave: (day, mode, amount, notes) async {
            final repository = ref.read(familyRepositoryProvider);
            if (payment) {
              await repository.recordPayment(month, day, amount, notes);
            } else {
              await repository.setMode(month, day, mode);
            }
            if (context.mounted) {
              ref.invalidate(familyMonthProvider(month));
              if (!payment) ref.invalidate(expenseLedgerProvider(month));
            }
          },
        ),
      );
    }

    return [
      ListTile(
        title: Text(data.plan.familyPayerName),
        subtitle: Text(data.history.modeOn(referenceDay).label),
      ),
      OutlinedButton(
        onPressed: () => openEditor(payment: false),
        child: const Text('เปลี่ยนรูปแบบตามวันที่'),
      ),
      for (final change in data.history.changes)
        ListTile(
          dense: true,
          title: Text(FamilyMode.fromValue(change.mode).label),
          subtitle: Text(
            'เริ่ม ${AppDateUtils.formatThaiDate(DateTime.parse(change.effectiveFrom))}',
          ),
        ),
      Card(
        child: Column(
          children: [
            _amount('ครอบครัวจ่ายตามแผน', data.forecast.gross),
            _amount('คาดว่าจะต้องชำระ', data.forecast.due),
            _amount('ครอบครัวจ่ายจริง', data.actual.gross),
            _amount('ยอดที่ต้องชำระ', data.actual.due),
            _amount('ชำระแล้ว', data.paid),
            _amount('ยอดค้างชำระ', data.remaining),
            if (data.excess.isPositive) _amount('ยอดที่ชำระเกิน', data.excess),
            if (data.actual.unusedSupport.isPositive)
              _amount('เงินสนับสนุนส่วนที่เหลือ', data.actual.unusedSupport),
          ],
        ),
      ),
      FilledButton(
        key: const Key('record_family_payment'),
        onPressed: data.remaining.isPositive
            ? () => openEditor(payment: true)
            : null,
        child: const Text('บันทึกยอดชำระ'),
      ),
      for (final payment in data.payments)
        ListTile(
          title: Text(
            MoneyFormatter.format(Money.fromSatang(payment.amountSatang)),
          ),
          subtitle: Text(
            [
              AppDateUtils.formatThaiDate(DateTime.parse(payment.date)),
              ?payment.notes,
            ].join(' · '),
          ),
        ),
    ];
  }

  Widget _amount(String title, Money amount) => ListTile(
    dense: true,
    title: Text(title),
    subtitle: Text(MoneyFormatter.format(amount)),
  );
}

class _FamilyEditor extends StatefulWidget {
  const _FamilyEditor({
    required this.month,
    required this.today,
    required this.payment,
    required this.initial,
    required this.onSave,
  });
  final YearMonth month;
  final DateTime today;
  final bool payment;
  final FamilyMode initial;
  final Future<void> Function(DateTime, FamilyMode, Money, String) onSave;

  @override
  State<_FamilyEditor> createState() => _FamilyEditorState();
}

class _FamilyEditorState extends State<_FamilyEditor> {
  late FamilyMode _mode = widget.initial;
  late DateTime _day = widget.payment || widget.month.contains(widget.today)
      ? widget.today
      : widget.month.firstDay;
  String _amount = '';
  String _notes = '';
  String? _error;
  bool _saving = false;

  Future<void> _save() async {
    final amount = _amount.trim();
    if (widget.payment && !RegExp(r'^\d{1,8}(\.\d{1,2})?$').hasMatch(amount)) {
      setState(() => _error = 'ระบุจำนวนเงินที่ชำระ');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.onSave(
        _day,
        _mode,
        widget.payment ? Money.parse(amount) : const Money.zero(),
        _notes,
      );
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
      child: AlertDialog(
        scrollable: true,
        title: Text(
          widget.payment ? 'บันทึกยอดชำระ' : 'เปลี่ยนรูปแบบการจัดการเงิน',
        ),
        content: SizedBox(
          width: 440,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(widget.payment ? 'วันที่ชำระ' : 'วันที่มีผล'),
                subtitle: Text(AppDateUtils.formatThaiDate(_day)),
                trailing: const Icon(Icons.calendar_month_outlined),
                onTap: _saving
                    ? null
                    : () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: _day,
                          firstDate: widget.month.firstDay,
                          lastDate: widget.payment
                              ? widget.today
                              : widget.month.lastDay,
                          currentDate: widget.today,
                        );
                        if (mounted && date != null) {
                          setState(() => _day = date);
                        }
                      },
              ),
              if (widget.payment) ...[
                TextField(
                  enabled: !_saving,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(labelText: 'ยอดชำระ (บาท)'),
                  onChanged: (value) => _amount = value,
                ),
                TextField(
                  enabled: !_saving,
                  maxLength: 500,
                  decoration: const InputDecoration(labelText: 'หมายเหตุ'),
                  onChanged: (value) => _notes = value,
                ),
              ] else
                DropdownButtonFormField<FamilyMode>(
                  initialValue: _mode,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'รูปแบบการจัดการเงิน',
                  ),
                  items: [
                    for (final mode in FamilyMode.values)
                      DropdownMenuItem(value: mode, child: Text(mode.label)),
                  ],
                  onChanged: _saving
                      ? null
                      : (mode) {
                          if (mode != null) setState(() => _mode = mode);
                        },
                ),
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
            onPressed: _saving ? null : _save,
            child: const Text('บันทึก'),
          ),
        ],
      ),
    );
  }
}
