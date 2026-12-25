import 'package:spendflow/shared/widgets/flow_ui.dart';

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import 'package:spendflow/app/router/app_routes.dart';
import 'package:spendflow/core/clock/clock_provider.dart';
import 'package:spendflow/core/database/database_provider.dart';
import 'package:spendflow/core/errors/app_exception.dart';
import 'package:spendflow/core/utils/date_utils.dart';
import 'package:spendflow/features/settings/data/backup_repository.dart';

class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({super.key});

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  static const _files = MethodChannel('spendflow/backup_files');
  bool _busy = false;

  Future<void> _run(
    Future<String?> Function(BackupRepository) operation,
  ) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final message = await operation(
        BackupRepository(ref.read(databaseProvider)),
      );
      if (mounted && message != null) _message(message);
    } on AppException catch (error) {
      if (mounted) _message(error.message);
    } on PlatformException {
      if (mounted) _message('เปิดหรือเขียนไฟล์ไม่ได้ กรุณาลองอีกครั้ง');
    } catch (_) {
      if (mounted) _message('ดำเนินการไม่สำเร็จ กรุณาลองอีกครั้ง');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _message(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<bool> _confirm(String title, String description, String action) async {
    var acknowledged = false;
    return await showDialog<bool>(
          context: context,
          builder: (context) => StatefulBuilder(
            builder: (context, update) => AlertDialog(
              scrollable: true,
              insetPadding: const EdgeInsets.all(12),
              title: Text(title),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(description),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      action == 'กู้คืน'
                          ? 'ฉันพร้อมแทนที่ข้อมูลในเครื่อง'
                          : 'ฉันเข้าใจว่าลบแล้วเรียกคืนไม่ได้',
                    ),
                    value: acknowledged,
                    onChanged: (v) => update(() => acknowledged = v ?? false),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text('ยกเลิก'),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.error,
                  ),
                  onPressed: acknowledged
                      ? () => Navigator.of(context).pop(true)
                      : null,
                  child: Text(action),
                ),
              ],
            ),
          ),
        ) ??
        false;
  }

  Future<String?> _export(BackupRepository backup) async {
    final today = ref.read(appClockProvider).today();
    final temp = await (await getTemporaryDirectory()).createTemp(
      'spendflow_export_',
    );
    try {
      final file = File('${temp.path}${Platform.pathSeparator}backup.sqlite');
      await backup.exportTo(file);
      if (!mounted) return null;
      final ok = await _files.invokeMethod<bool>('export', {
        'path': file.path,
        'name': 'SpendFlow-${AppDateUtils.toIsoDate(today)}.spendflow-backup',
      });
      return ok == true ? 'สำรองข้อมูลเรียบร้อย' : null;
    } finally {
      await temp.delete(recursive: true);
    }
  }

  Future<String?> _restore(BackupRepository backup) async {
    final temp = await (await getTemporaryDirectory()).createTemp(
      'spendflow_import_',
    );
    try {
      final file = File('${temp.path}${Platform.pathSeparator}restore.sqlite');
      final ok = await _files.invokeMethod<bool>('import', {'path': file.path});
      if (ok != true || !mounted) return null;
      final version = await backup.inspect(file);
      if (!mounted) return null;
      final confirmed = await _confirm(
        'กู้คืนข้อมูลสำรอง',
        'ไฟล์สำรองใช้ฐานข้อมูลเวอร์ชัน $version การกู้คืนจะแทนที่ข้อมูลทั้งหมดในเครื่อง',
        'กู้คืน',
      );
      if (!confirmed || !mounted) return null;
      await backup.restoreFrom(file);
      if (mounted) ref.invalidate(databaseProvider);
      return 'กู้คืนข้อมูลเรียบร้อย';
    } finally {
      await temp.delete(recursive: true);
    }
  }

  Future<String?> _reset(BackupRepository backup) async {
    final confirmed = await _confirm(
      'ล้างข้อมูลทั้งหมด',
      'รายการทั้งหมดในเครื่องจะถูกลบและค่าตั้งต้นจะถูกสร้างใหม่',
      'ล้างข้อมูล',
    );
    if (!confirmed || !mounted) return null;
    await backup.reset();
    if (mounted) ref.invalidate(databaseProvider);
    return 'ล้างข้อมูลเรียบร้อย';
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('สำรองและกู้คืนข้อมูล'),
          leading: context.canPop()
              ? null
              : BackButton(
                  onPressed: () {
                    if (!_busy) context.go(AppRoutes.settings);
                  },
                ),
        ),
        body: SafeArea(
          top: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  if (_busy) const LinearProgressIndicator(),
                  FlowColumns(
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        FlowPanel('สำรองข้อมูล', [
                          ListTile(
                            key: const Key('export_backup'),
                            leading: const Icon(Icons.save_alt),
                            title: const Text('บันทึกไฟล์สำรอง'),
                            subtitle: const Text(
                              'ไฟล์รวมข้อมูลทั้งหมดและไม่ได้เข้ารหัส',
                            ),
                            enabled: !_busy,
                            onTap: () => _run(_export),
                          ),
                          const Text('ควรเก็บไฟล์ไว้ในที่ส่วนตัว'),
                        ]),
                        flowGap,
                        FlowPanel('กู้คืน', [
                          ListTile(
                            key: const Key('restore_backup'),
                            leading: const Icon(Icons.restore),
                            title: const Text('กู้คืนจากไฟล์สำรอง'),
                            subtitle: const Text('ตรวจสอบก่อนแทนที่ข้อมูล'),
                            enabled: !_busy,
                            onTap: () => _run(_restore),
                          ),
                        ]),
                      ],
                    ),
                    FlowPanel('ล้างข้อมูลในเครื่อง', [
                      const Text('ลบทุกแผนและรายการในแอป แล้วคืนค่าตั้งต้น'),
                      ListTile(
                        key: const Key('reset_spendflow'),
                        leading: Icon(
                          Icons.delete_forever_outlined,
                          color: Theme.of(context).colorScheme.error,
                        ),
                        title: const Text('ล้างข้อมูลทั้งหมด'),
                        enabled: !_busy,
                        onTap: () => _run(_reset),
                      ),
                    ]),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
