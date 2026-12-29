import 'dart:io';
import 'dart:isolate';

import 'package:spendflow/core/database/app_database.dart';
import 'package:spendflow/core/database/migrations/database_seeder.dart';
import 'package:spendflow/core/errors/app_exception.dart';
import 'package:spendflow/features/settings/data/backup_validator.dart';

class BackupRepository {
  const BackupRepository(this._database);

  final AppDatabase _database;

  Future<void> exportTo(File destination) async {
    if (await destination.exists()) {
      throw const AppException('ไฟล์ปลายทางมีอยู่แล้ว');
    }
    await _database.customStatement('VACUUM INTO ?', [destination.path]);
  }

  Future<int> inspect(File file) {
    return _withValidatedCopy(file, (_, _, version) async => version);
  }

  Future<void> restoreFrom(File source) {
    // Revalidate the exact copy we attach, even after a successful preview.
    return _withValidatedCopy(
      source,
      (file, columns, _) => _replaceTables(file, columns),
    );
  }

  Future<T> _withValidatedCopy<T>(
    File source,
    Future<T> Function(File, Map<String, List<String>>, int) action,
  ) async {
    if (!await source.exists()) {
      throw const AppException('ไม่พบไฟล์สำรอง');
    }
    final work = await source.parent.createTemp('spendflow_restore_');
    try {
      final file = await source.copy(
        '${work.path}${Platform.pathSeparator}restore.sqlite',
      );
      final validator = BackupValidator(_database);
      final version = await Isolate.run(() => validator.prepare(file));
      return await action(file, validator.columns, version);
    } finally {
      try {
        await work.delete(recursive: true);
      } on FileSystemException {
        // The enclosing import cache retries cleanup. A committed restore
        // must still refresh the UI, even if Android removed a cache file.
      }
    }
  }

  Future<void> reset() async {
    await _database.transaction(() async {
      await _clearTables(
        _database.allTables.map((table) => table.actualTableName),
      );
      await DatabaseSeeder.seed(_database);
    });
  }

  Future<void> _replaceTables(
    File staging,
    Map<String, List<String>> tables,
  ) async {
    await _database.customStatement('ATTACH DATABASE ? AS spendflow_restore', [
      staging.path,
    ]);
    try {
      await _database.transaction(() async {
        await _clearTables(tables.keys);
        for (final entry in tables.entries) {
          final table = _identifier(entry.key);
          final columns = entry.value.map(_identifier).join(', ');
          await _database.customStatement(
            'INSERT INTO main.$table ($columns) SELECT $columns FROM spendflow_restore.$table',
          );
        }
        if ((await _database
                .customSelect('PRAGMA main.foreign_key_check')
                .get())
            .isNotEmpty) {
          throw const AppException('ไฟล์สำรองมีข้อมูลอ้างอิงไม่ถูกต้อง');
        }
      });
    } finally {
      await _database.customStatement('DETACH DATABASE spendflow_restore');
    }
  }

  Future<void> _clearTables(Iterable<String> tables) async {
    for (final table in tables.toList().reversed) {
      await _database.customStatement('DELETE FROM main.${_identifier(table)}');
    }
  }
}

String _identifier(String value) => '"${value.replaceAll('"', '""')}"';
