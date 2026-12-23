import 'dart:io';
import 'dart:isolate';

import 'package:drift/native.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:spendflow/core/database/app_database.dart';
import 'package:spendflow/core/database/migrations/database_seeder.dart';
import 'package:spendflow/core/errors/app_exception.dart';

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
    final path = file.path;
    final latest = _database.schemaVersion;
    return Isolate.run(() => _inspectDatabase(path, latest));
  }

  Future<void> restoreFrom(File source) async {
    await inspect(source);
    final work = await source.parent.createTemp('spendflow_restore_');
    try {
      final staging = await source.copy(_inside(work, 'restore.sqlite').path);
      final columns = {
        for (final table in _database.allTables)
          table.actualTableName: table.$columns
              .map((column) => column.$name)
              .toList(),
      };
      final path = staging.path;
      final latest = _database.schemaVersion;
      await Isolate.run(() => _prepareStaging(path, latest, columns));
      await exportTo(_inside(work, 'previous.sqlite'));
      await _replaceTables(staging, columns);
    } finally {
      await work.delete(recursive: true);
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

File _inside(Directory directory, String name) =>
    File('${directory.path}${Platform.pathSeparator}$name');

String _identifier(String value) => '"${value.replaceAll('"', '""')}"';

int _inspectDatabase(String path, int latest) {
  try {
    final sqlite = sqlite3.open(path, mode: OpenMode.readOnly);
    try {
      sqlite.execute('PRAGMA trusted_schema = OFF');
      final version =
          sqlite.select('PRAGMA user_version').single.values.single as int;
      if (version < 1 || version > latest) {
        throw const AppException('แอปไม่รองรับเวอร์ชันของไฟล์สำรอง');
      }
      final schema = sqlite.select(
        "SELECT name, type FROM sqlite_schema WHERE name NOT LIKE 'sqlite_%'",
      );
      final tables = {
        for (final row in schema)
          if (row['type'] == 'table') row['name'],
      };
      if (!tables.containsAll(['app_settings', 'monthly_plans', 'day_types']) ||
          schema.any(
            (row) => row['type'] == 'trigger' || row['type'] == 'view',
          )) {
        throw const AppException('ไฟล์นี้ไม่ใช่ฐานข้อมูลสำรองของ SpendFlow');
      }
      final integrity = sqlite.select('PRAGMA integrity_check');
      if (integrity.length != 1 ||
          integrity.single.values.single != 'ok' ||
          sqlite.select('PRAGMA foreign_key_check').isNotEmpty) {
        throw const AppException('ไฟล์สำรองเสียหายหรือข้อมูลอ้างอิงไม่ครบ');
      }
      return version;
    } finally {
      sqlite.close();
    }
  } on SqliteException {
    throw const AppException('เปิดไฟล์สำรองไม่ได้ กรุณาตรวจสอบไฟล์');
  }
}

Future<void> _prepareStaging(
  String path,
  int latest,
  Map<String, List<String>> columns,
) async {
  if (_inspectDatabase(path, latest) < latest) {
    final staged = AppDatabase.forTesting(NativeDatabase(File(path)));
    try {
      if (await staged.getDatabaseVersion() != latest) {
        throw const AppException('อัปเกรดไฟล์สำรองไม่สำเร็จ');
      }
    } finally {
      await staged.close();
    }
    _inspectDatabase(path, latest);
  }
  _inspectColumns(path, columns);
}

void _inspectColumns(String path, Map<String, List<String>> tables) {
  final sqlite = sqlite3.open(path, mode: OpenMode.readOnly);
  try {
    final names = sqlite
        .select(
          "SELECT name FROM sqlite_schema WHERE type = 'table' AND name NOT LIKE 'sqlite_%'",
        )
        .map((row) => row['name'])
        .toSet();
    if (names.length != tables.length || !names.containsAll(tables.keys)) {
      throw const AppException('โครงสร้างตารางในไฟล์สำรองไม่ตรงกับ SpendFlow');
    }
    for (final entry in tables.entries) {
      final actual = sqlite
          .select('PRAGMA table_info(${_identifier(entry.key)})')
          .map((row) => row['name'])
          .toSet();
      if (actual.length != entry.value.length ||
          !actual.containsAll(entry.value)) {
        throw const AppException(
          'โครงสร้างข้อมูลในไฟล์สำรองไม่ตรงกับ SpendFlow',
        );
      }
    }
  } finally {
    sqlite.close();
  }
}
