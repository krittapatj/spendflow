import 'package:spendflow/shared/widgets/flow_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:spendflow/app/router/app_routes.dart';
import 'package:spendflow/core/database/app_database.dart';
import 'package:spendflow/core/errors/app_exception.dart';
import 'package:spendflow/features/calendar/presentation/calendar_providers.dart';
import 'package:spendflow/features/expense/presentation/expense_plan_providers.dart';
import 'package:spendflow/features/expense/presentation/expense_tracking_providers.dart';
import 'package:spendflow/features/income/presentation/income_providers.dart';
import 'package:spendflow/features/reports/presentation/report_provider.dart';
import 'package:spendflow/features/settings/presentation/providers/settings_preferences_provider.dart';
import 'package:spendflow/shared/widgets/error_state.dart';
import 'package:spendflow/shared/widgets/loading_indicator.dart';

class SettingsManagementScreen extends ConsumerWidget {
  const SettingsManagementScreen({super.key});

  Future<void> _category(
    BuildContext context,
    WidgetRef ref, {
    ExpenseCategoryRow? entry,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _SettingsEditor(
        title: entry == null ? 'เพิ่มหมวดหมู่รายจ่าย' : 'แก้ไขหมวดหมู่รายจ่าย',
        fieldLabel: 'ชื่อหมวดหมู่',
        name: entry?.name ?? '',
        onSave: (name, _, _) async {
          await ref
              .read(settingsRepositoryProvider)
              .saveCategory(name, id: entry?.id);
          if (context.mounted) {
            ref.invalidate(settingsCatalogProvider);
            ref.invalidate(expenseMonthProvider);
            ref.invalidate(expenseLedgerProvider);
            ref.invalidate(reportProvider);
          }
        },
      ),
    );
  }

  Future<void> _dayType(
    BuildContext context,
    WidgetRef ref, {
    DayTypeRow? entry,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _SettingsEditor(
        title: entry == null ? 'เพิ่มประเภทวัน' : 'แก้ไขประเภทวัน',
        fieldLabel: 'ชื่อประเภทวัน',
        name: entry?.name ?? '',
        switchLabel: 'นับเป็นวันทำงาน',
        flag: entry?.isWorkDay ?? false,
        showActive: entry != null && !entry.isSystem,
        active: entry?.isActive ?? true,
        onSave: (name, workday, active) async {
          await ref
              .read(settingsRepositoryProvider)
              .saveDayType(
                name,
                isWorkDay: workday,
                isActive: active,
                row: entry,
              );
          if (context.mounted) {
            ref.invalidate(settingsCatalogProvider);
            ref.invalidate(calendarMonthProvider);
            ref.invalidate(expenseMonthProvider);
            ref.invalidate(expenseLedgerProvider);
            ref.invalidate(incomeMonthProvider);
            ref.invalidate(reportProvider);
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preferences = ref.watch(appPreferencesProvider);
    final catalog = ref.watch(settingsCatalogProvider);
    final section = GoRouterState.of(context).uri.queryParameters['section'];
    return Scaffold(
      appBar: AppBar(
        title: Text(switch (section) {
          'defaults' => 'ค่าตั้งต้น',
          'categories' => 'หมวดหมู่รายจ่าย',
          'days' => 'ประเภทวัน',
          _ => 'ค่าตั้งต้นและหมวดหมู่',
        }),
        leading: context.canPop()
            ? null
            : BackButton(onPressed: () => context.go(AppRoutes.settings)),
      ),
      body: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (section != 'categories' && section != 'days')
                  preferences.when(
                    loading: () => const LoadingIndicator(),
                    error: (_, _) => ErrorState(
                      message: 'โหลดค่าตั้งต้นไม่สำเร็จ',
                      onRetry: () => ref.invalidate(appPreferencesProvider),
                    ),
                    data: (values) => FlowPanel('แผนรายเดือนใหม่', [
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('ค่าตั้งต้นของแผนและปฏิทิน'),
                        subtitle: Text(
                          'ผู้สนับสนุน: ${values.defaultPayer} · เริ่มสัปดาห์วัน${values.weekStartsSunday ? 'อาทิตย์' : 'จันทร์'}',
                        ),
                        trailing: const Icon(Icons.edit_outlined),
                        onTap: () => showDialog<void>(
                          context: context,
                          barrierDismissible: false,
                          builder: (_) => _SettingsEditor(
                            title: 'แก้ไขค่าตั้งต้น',
                            fieldLabel: 'ชื่อผู้สนับสนุนในแผนใหม่',
                            name: values.defaultPayer,
                            switchLabel: 'เริ่มสัปดาห์วันอาทิตย์',
                            flag: values.weekStartsSunday,
                            onSave: (name, sunday, _) => ref
                                .read(settingsRepositoryProvider)
                                .savePreferences(
                                  payer: name,
                                  startsOnSunday: sunday,
                                ),
                          ),
                        ),
                      ),
                      const Text('การเปลี่ยนชื่อผู้สนับสนุนไม่มีผลกับแผนเดิม'),
                    ]),
                  ),
                const SizedBox(height: 12),
                if (section != 'defaults')
                  ...catalog.when(
                    loading: () => const [LoadingIndicator()],
                    error: (_, _) => [
                      ErrorState(
                        message: 'โหลดหมวดหมู่และประเภทวันไม่สำเร็จ',
                        onRetry: () => ref.invalidate(settingsCatalogProvider),
                      ),
                    ],
                    data: (data) => [
                      if (section != 'days')
                        FlowPanel('หมวดหมู่รายจ่าย', [
                          TextButton.icon(
                            onPressed: () => _category(context, ref),
                            icon: const Icon(Icons.add),
                            label: const Text('เพิ่มหมวดหมู่'),
                          ),
                          for (final row in data.categories)
                            ListTile(
                              title: Text(row.name),
                              trailing: const Icon(Icons.edit_outlined),
                              onTap: () => _category(context, ref, entry: row),
                            ),
                        ]),
                      flowGap,
                      if (section != 'categories')
                        FlowPanel('ประเภทวัน', [
                          TextButton.icon(
                            onPressed: () => _dayType(context, ref),
                            icon: const Icon(Icons.add),
                            label: const Text('เพิ่มประเภทวัน'),
                          ),
                          for (final row in data.dayTypes)
                            ListTile(
                              title: Text(row.name),
                              subtitle: Text(
                                !row.isActive
                                    ? 'ปิดใช้งาน'
                                    : row.isWorkDay
                                    ? 'วันทำงาน'
                                    : 'วันไม่ทำงาน',
                              ),
                              trailing: const Icon(Icons.edit_outlined),
                              onTap: () => _dayType(context, ref, entry: row),
                            ),
                        ]),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SettingsEditor extends StatefulWidget {
  const _SettingsEditor({
    required this.title,
    required this.fieldLabel,
    required this.name,
    required this.onSave,
    this.switchLabel,
    this.flag = false,
    this.showActive = false,
    this.active = true,
  });

  final String title;
  final String fieldLabel;
  final String name;
  final String? switchLabel;
  final bool flag;
  final bool showActive;
  final bool active;
  final Future<void> Function(String, bool, bool) onSave;

  @override
  State<_SettingsEditor> createState() => _SettingsEditorState();
}

class _SettingsEditorState extends State<_SettingsEditor> {
  late String _name = widget.name;
  late bool _flag = widget.flag;
  late bool _active = widget.active;
  bool _saving = false;
  String? _error;

  Future<void> _save() async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.onSave(_name, _flag, _active);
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
    final label = widget.switchLabel;
    return PopScope(
      canPop: !_saving,
      child: FlowEditor(
        title: Text(widget.title),
        content: FlowPanel('', [
          TextFormField(
            enabled: !_saving,
            initialValue: _name,
            maxLength: 100,
            decoration: InputDecoration(labelText: widget.fieldLabel),
            onChanged: (value) => _name = value,
          ),
          if (label == 'เริ่มสัปดาห์วันอาทิตย์') ...[
            const Text('เริ่มสัปดาห์ด้วย'),
            Wrap(
              spacing: 8,
              children: [
                for (final sunday in [false, true])
                  ChoiceChip(
                    label: Text(sunday ? 'วันอาทิตย์' : 'วันจันทร์'),
                    selected: _flag == sunday,
                    onSelected: _saving
                        ? null
                        : (_) => setState(() => _flag = sunday),
                  ),
              ],
            ),
          ] else if (label != null)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(label),
              value: _flag,
              onChanged: _saving
                  ? null
                  : (value) => setState(() => _flag = value),
            ),
          if (widget.showActive)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('เปิดใช้งาน'),
              value: _active,
              onChanged: _saving
                  ? null
                  : (value) => setState(() => _active = value),
            ),
          if (_error case final error?)
            Text(
              error,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
        ]),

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
