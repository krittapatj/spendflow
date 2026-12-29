import 'dart:io';

import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

abstract final class BackupCache {
  static const _export = 'spendflow_export_';
  static const _import = 'spendflow_import_';

  static Future<T> use<T>({
    required bool exporting,
    required Future<T> Function(File file) action,
  }) async {
    final cache = await getTemporaryDirectory();
    final work = await cache.createTemp(exporting ? _export : _import);
    try {
      final name = exporting ? 'backup.sqlite' : 'restore.sqlite';
      return await action(File(path.join(work.path, name)));
    } finally {
      await _remove(work);
    }
  }

  /// Run once before the UI can start a new backup. Android can kill the app
  /// while the document picker is open, before the usual finally block runs.
  static Future<void> cleanAbandoned({Directory? cache}) async {
    try {
      cache ??= await getTemporaryDirectory();
      await for (final entry in cache.list(followLinks: false)) {
        if (entry is! Directory) continue;
        final name = path.basename(entry.path);
        if (name.startsWith(_export) || name.startsWith(_import)) {
          await _remove(entry);
        }
      }
    } on Exception {
      // An unavailable cache must not prevent access to the live database.
    }
  }

  static Future<void> _remove(Directory directory) async {
    try {
      await directory.delete(recursive: true);
    } on FileSystemException {
      // Retry any leftovers at next launch, without misreporting restore status.
    }
  }
}
