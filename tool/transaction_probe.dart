import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';
import 'package:spendflow/core/database/app_database.dart';

// Run only on a disposable Android test device, never as the app entry point.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final dir = await getApplicationSupportDirectory();
  final file = File('${dir.path}/sf8-interruption-probe.sqlite');
  final db = AppDatabase.forTesting(NativeDatabase(file));
  const key = 'probe';
  try {
    final state = await db.appSettingsDao.getValue(key);
    if (state == null) {
      await db.appSettingsDao.setValue(key, 'committed');
      await db.customStatement('PRAGMA cache_size = 8');
      await db.transaction(() async {
        await db.appSettingsDao.setValue(key, 'uncommitted');
        await db.appSettingsDao.setValue('payload', 'x' * 262144);
        if (await db.appSettingsDao.getValue(key) != 'uncommitted') {
          throw StateError('Update failed');
        }
        debugPrint('SF8_PROBE_READY');
        await Future<void>.delayed(const Duration(minutes: 2));
        throw StateError('Timed out waiting for force-stop');
      });
    } else {
      final integrity = await db
          .customSelect('PRAGMA integrity_check')
          .getSingle();
      if (state != 'committed' ||
          await db.appSettingsDao.getValue('payload') != null ||
          integrity.data.values.single != 'ok') {
        throw StateError('Failed to recover the committed state');
      }
      await db.appSettingsDao.setValue(key, 'retry');
      if (await db.appSettingsDao.getValue(key) != 'retry') {
        throw StateError('Retry failed');
      }
      debugPrint('SF8_PROBE_RECOVERED');
    }
  } finally {
    await db.close();
  }
}
