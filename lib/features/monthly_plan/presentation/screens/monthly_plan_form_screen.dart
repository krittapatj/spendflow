import 'package:spendflow/shared/widgets/flow_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:spendflow/app/router/app_routes.dart';
import 'package:spendflow/core/errors/app_exception.dart';
import 'package:spendflow/core/utils/date_utils.dart';
import 'package:spendflow/features/monthly_plan/domain/entities/family_mode.dart';
import 'package:spendflow/features/monthly_plan/domain/entities/monthly_plan.dart';
import 'package:spendflow/features/monthly_plan/domain/entities/monthly_plan_draft.dart';
import 'package:spendflow/features/monthly_plan/domain/entities/monthly_plan_exception.dart';
import 'package:spendflow/features/monthly_plan/presentation/providers/monthly_plan_providers.dart';
import 'package:spendflow/features/monthly_plan/presentation/providers/selected_month_provider.dart';
import 'package:spendflow/features/monthly_plan/presentation/widgets/monthly_plan_month_picker.dart';
import 'package:spendflow/features/reports/presentation/report_provider.dart';
import 'package:spendflow/shared/domain/value_objects/year_month.dart';
import 'package:spendflow/features/settings/presentation/providers/settings_preferences_provider.dart';
import 'package:spendflow/shared/widgets/error_state.dart';
import 'package:spendflow/shared/widgets/loading_indicator.dart';

class MonthlyPlanFormScreen extends ConsumerWidget {
  final int? planId;

  const MonthlyPlanFormScreen({super.key, this.planId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = planId;
    final preferences = id == null ? ref.watch(appPreferencesProvider) : null;
    return Scaffold(
      appBar: AppBar(
        title: Text(id == null ? 'สร้างแผนรายเดือน' : 'แก้ไขแผนรายเดือน'),
      ),
      body: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: id == null
                ? preferences!.when(
                    loading: () => const LoadingIndicator(),
                    error: (_, _) => _MonthlyPlanEditor(
                      initialMonth: ref.watch(selectedMonthProvider),
                    ),
                    data: (value) => _MonthlyPlanEditor(
                      initialMonth: ref.watch(selectedMonthProvider),
                      preferredPayer: value.defaultPayer,
                    ),
                  )
                : ref
                      .watch(monthlyPlanProvider(id))
                      .when(
                        loading: () => const LoadingIndicator(),
                        error: (error, stack) => SingleChildScrollView(
                          child: ErrorState(
                            message: 'โหลดแผนรายเดือนไม่สำเร็จ',
                            onRetry: () =>
                                ref.invalidate(monthlyPlanProvider(id)),
                          ),
                        ),
                        data: (plan) {
                          if (plan == null) {
                            return const SingleChildScrollView(
                              child: ErrorState(message: 'ไม่พบแผนรายเดือนนี้'),
                            );
                          }
                          return _MonthlyPlanEditor(
                            key: ValueKey(plan.id),
                            initialMonth: plan.yearMonth,
                            plan: plan,
                          );
                        },
                      ),
          ),
        ),
      ),
    );
  }
}

class _MonthlyPlanEditor extends ConsumerStatefulWidget {
  final YearMonth initialMonth;
  final MonthlyPlan? plan;

  final String? preferredPayer;

  const _MonthlyPlanEditor({
    super.key,
    required this.initialMonth,
    this.plan,
    this.preferredPayer,
  });

  @override
  ConsumerState<_MonthlyPlanEditor> createState() => _MonthlyPlanEditorState();
}

class _MonthlyPlanEditorState extends ConsumerState<_MonthlyPlanEditor> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _payer;
  late final TextEditingController _notes;
  late YearMonth _month;
  late FamilyMode _familyMode;
  bool _busy = false;
  bool _duplicate = false;
  int? _copySourcePlanId;
  String? _error;

  @override
  void initState() {
    super.initState();
    _month = widget.initialMonth;
    final defaults = MonthlyPlanDraft(yearMonth: _month);
    _familyMode = widget.plan?.familyMode ?? defaults.familyMode;
    _payer = TextEditingController(
      text:
          widget.plan?.familyPayerName ??
          widget.preferredPayer ??
          defaults.familyPayerName,
    );
    _notes = TextEditingController(text: widget.plan?.notes);
  }

  @override
  void dispose() {
    _payer.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickMonth() async {
    final month = await showDialog<YearMonth>(
      context: context,
      builder: (context) => MonthlyPlanMonthPicker(initialMonth: _month),
    );
    if (!mounted || month == null || month == _month) return;
    setState(() {
      _month = month;
      _copySourcePlanId = null;
      _duplicate = false;
      _error = null;
    });
  }

  Future<void> _copyPreviousMonth() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final previous = await ref
          .read(monthlyPlanServiceProvider)
          .copyPreviousSettings(_month);
      if (!mounted) return;
      if (previous == null) {
        _showMessage('ไม่พบแผนของเดือนก่อนหน้า');
        return;
      }
      setState(() {
        _copySourcePlanId = previous.copySourcePlanId;
        _familyMode = previous.familyMode;
        _payer.text = previous.familyPayerName;
      });
    } catch (_) {
      if (mounted) _showMessage('คัดลอกการตั้งค่าไม่สำเร็จ กรุณาลองอีกครั้ง');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _openExistingPlan() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final plan = await ref
          .read(monthlyPlanServiceProvider)
          .findByMonth(_month);
      if (!mounted) return;
      if (plan == null) {
        setState(() {
          _duplicate = false;
          _error = null;
        });
        return;
      }
      context.pushReplacement(AppRoutes.monthlyPlanEditLocation(plan.id));
    } catch (_) {
      if (mounted) _showMessage('เปิดแผนรายเดือนไม่สำเร็จ กรุณาลองอีกครั้ง');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _duplicate = false;
      _error = null;
    });
    final draft = MonthlyPlanDraft(
      yearMonth: _month,
      familyMode: _familyMode,
      familyPayerName: _payer.text,
      notes: _notes.text,
      copySourcePlanId: _copySourcePlanId,
    );
    try {
      final service = ref.read(monthlyPlanServiceProvider);
      final id = widget.plan?.id;
      if (id == null) {
        await service.create(draft);
      } else {
        await service.update(id, draft);
      }
      if (!mounted) return;
      ref.invalidate(reportProvider);
      if (id == null) {
        ref.read(selectedMonthProvider.notifier).selectMonth(_month);
      }
      context.pop();
    } on DuplicateMonthlyPlanException {
      if (!mounted) return;
      setState(() {
        _duplicate = true;
        _error = 'มีแผนรายเดือนนี้แล้ว';
      });
    } on AppException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'บันทึกแผนรายเดือนไม่สำเร็จ กรุณาลองอีกครั้ง');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _showMessage(String message) => setState(() => _error = message);
  Future<void> _confirmDelete(MonthlyPlan plan) async {
    final month = AppDateUtils.formatThaiMonth(plan.yearMonth);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: const Text('ลบแผนรายเดือน'),
        content: Text('ต้องการลบแผนเดือน $month หรือไม่'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('ยกเลิก'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('ลบแผน'),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true || _busy) return;
    setState(() => _busy = true);
    try {
      await ref.read(monthlyPlanServiceProvider).delete(plan.id);
      if (!mounted) return;
      ref.invalidate(reportProvider);
      context.pop();
    } on AppException catch (error) {
      if (mounted) _showMessage(error.message);
    } catch (_) {
      if (mounted) _showMessage('ลบแผนรายเดือนไม่สำเร็จ กรุณาลองอีกครั้ง');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.plan != null;
    final monthLabel = AppDateUtils.formatThaiMonth(_month);
    final theme = Theme.of(context);
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FlowColumns(
                    FlowPanel('', [
                      Text(
                        editing ? 'เดือนของแผน' : 'เดือนที่ต้องการสร้าง',
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: 8),
                      if (editing)
                        Text(monthLabel, style: theme.textTheme.titleLarge)
                      else ...[
                        OutlinedButton.icon(
                          key: const Key('monthly_plan_pick_month'),
                          onPressed: _busy ? null : _pickMonth,
                          icon: const Icon(Icons.calendar_month_outlined),
                          label: Text(monthLabel),
                        ),
                        const SizedBox(height: 4),
                        TextButton.icon(
                          key: const Key('copy_previous_month'),
                          onPressed:
                              _busy || (_month.year == 1 && _month.month == 1)
                              ? null
                              : _copyPreviousMonth,
                          icon: const Icon(Icons.copy_outlined),
                          label: const Text('คัดลอกการตั้งค่าเดือนก่อน'),
                        ),
                        const Text(
                          'คัดลอกแผนประจำและรูปแบบสัปดาห์ ไม่รวมยอดจริง',
                        ),
                        if (_copySourcePlanId != null)
                          ListTile(
                            title: const Text(
                              'คัดลอกรูปแบบสัปดาห์และแผนรายรับรายจ่ายประจำเมื่อบันทึก',
                            ),
                            trailing: IconButton(
                              tooltip: 'ยกเลิกการคัดลอกแผนประจำ',
                              onPressed: _busy
                                  ? null
                                  : () => setState(
                                      () => _copySourcePlanId = null,
                                    ),
                              icon: const Icon(Icons.close),
                            ),
                          ),
                      ],
                    ]),
                    FlowPanel('วิธีจัดการเงิน', [
                      flowGap,
                      DropdownButtonFormField<FamilyMode>(
                        key: ValueKey(_familyMode),
                        initialValue: _familyMode,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'รูปแบบการจัดการเงิน',
                        ),
                        items: [
                          for (final mode in FamilyMode.values)
                            DropdownMenuItem(
                              value: mode,
                              child: Text(mode.label),
                            ),
                        ],
                        onChanged: _busy
                            ? null
                            : (mode) {
                                if (mode != null) {
                                  setState(() => _familyMode = mode);
                                }
                              },
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _familyMode.description,
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        key: const Key('monthly_plan_payer'),
                        controller: _payer,
                        enabled: !_busy,
                        maxLength: MonthlyPlanDraft.maxFamilyPayerNameLength,
                        decoration: const InputDecoration(
                          labelText: 'ชื่อผู้สนับสนุน',
                        ),
                        textInputAction: TextInputAction.next,
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                            ? 'กรุณาระบุชื่อผู้สนับสนุน'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        key: const Key('monthly_plan_notes'),
                        controller: _notes,
                        enabled: !_busy,
                        minLines: 2,
                        maxLines: 4,
                        maxLength: MonthlyPlanDraft.maxNotesLength,
                        decoration: const InputDecoration(
                          labelText: 'หมายเหตุ',
                          hintText: 'ระบุเพิ่มเติม (ไม่บังคับ)',
                          alignLabelWithHint: true,
                        ),
                      ),
                    ]),
                  ),
                  if (widget.plan case final plan?) ...[
                    flowGap,
                    OutlinedButton.icon(
                      key: ValueKey('delete_monthly_plan_${plan.id}'),
                      onPressed: _busy ? null : () => _confirmDelete(plan),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: theme.colorScheme.error,
                        side: BorderSide(color: theme.colorScheme.error),
                      ),
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('ลบแผนเดือนนี้'),
                    ),
                  ],
                  if (_error case final error?) ...[
                    const SizedBox(height: 12),
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        error,
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                    ),
                  ],
                  if (_duplicate)
                    TextButton(
                      onPressed: _busy ? null : _openExistingPlan,
                      child: const Text('เปิดแผนเดิม'),
                    ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: FilledButton(
              key: const Key('save_monthly_plan'),
              onPressed: _busy ? null : _save,
              child: const Text('บันทึกแผนรายเดือน'),
            ),
          ),
        ],
      ),
    );
  }
}
