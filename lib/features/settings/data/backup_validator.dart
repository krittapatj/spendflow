import 'dart:io';

import 'package:drift/drift.dart' show DriftSqlType, GeneratedColumn;
import 'package:drift/native.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:spendflow/core/constants/database_constants.dart';
import 'package:spendflow/core/database/app_database.dart';
import 'package:spendflow/core/errors/app_exception.dart';

/// Only plain schema metadata crosses into the validation isolate.
class BackupValidator {
  BackupValidator(AppDatabase database) : _latest = database.schemaVersion {
    for (final table in database.allTables) {
      final name = table.actualTableName;
      columns[name] = table.$columns.map((column) => column.$name).toList();
      _checks[name] = [
        ...table.$columns.map(_invalidValue),
        ?_invalidRows[name],
      ].join(' OR ');
    }
  }

  final int _latest;
  final columns = <String, List<String>>{};
  final _checks = <String, String>{};

  /// [file] is a disposable copy. Return the original version for confirmation.
  Future<int> prepare(File file) async {
    try {
      final version = _inspect(file);
      if (version < _latest) {
        final staged = AppDatabase.forTesting(
          NativeDatabase(file, setup: _disableTrustedSchema),
        );
        try {
          await staged.getDatabaseVersion();
        } finally {
          await staged.close();
        }
        if (_inspect(file) != _latest) {
          throw const AppException('อัปเกรดไฟล์สำรองไม่สำเร็จ');
        }
      }
      return version;
    } on SqliteException {
      throw const AppException('เปิดไฟล์สำรองไม่ได้ กรุณาตรวจสอบไฟล์');
    }
  }

  int _inspect(File file) {
    final db = sqlite3.open(file.path, mode: OpenMode.readOnly);
    try {
      _disableTrustedSchema(db);
      final version =
          db.select('PRAGMA user_version').single.values.single as int;
      if (version < 1 || version > _latest) {
        throw const AppException('แอปไม่รองรับเวอร์ชันของไฟล์สำรอง');
      }
      _checkSchema(db, version);
      final integrity = db.select('PRAGMA integrity_check(1)');
      if (integrity.length != 1 ||
          integrity.single.values.single != 'ok' ||
          db
              .select('SELECT 1 FROM pragma_foreign_key_check LIMIT 1')
              .isNotEmpty) {
        throw const AppException('ไฟล์สำรองเสียหายหรือข้อมูลอ้างอิงไม่ครบ');
      }
      if (version == _latest) {
        final defaults = db.select(
          "SELECT COUNT(DISTINCT code) FROM day_types WHERE is_system = 1 "
          'AND is_active = 1 AND code COLLATE BINARY IN (?, ?)',
          [DatabaseConstants.officeDayCode, DatabaseConstants.weekendDayCode],
        );
        if (defaults.single.values.single != 2) {
          throw const AppException('ไฟล์สำรองขาดประเภทวันเริ่มต้นของปฏิทิน');
        }
        for (final entry in _checks.entries) {
          // Table and column names come exclusively from the app's Drift schema.
          final invalid = db.select(
            'SELECT 1 FROM "${entry.key}" WHERE ${entry.value} LIMIT 1',
          );
          if (invalid.isNotEmpty) {
            throw const AppException('พบข้อมูลไม่ถูกต้องในไฟล์สำรอง');
          }
        }
      }
      return version;
    } finally {
      db.close();
    }
  }

  void _checkSchema(Database db, int version) {
    const invalid = AppException('โครงสร้างไฟล์สำรองไม่ตรงกับ SpendFlow');
    final tables = <String>{};
    for (final row in db.select('PRAGMA main.table_list')) {
      final name = row['name'] as String;
      if (row['type'] != 'table') throw invalid;
      if (name.startsWith('sqlite_')) continue;
      if (!columns.containsKey(name)) throw invalid;
      tables.add(name);
      // table_info omits generated and hidden columns.
      final fields = db.select('PRAGMA main.table_xinfo("$name")');
      final expected = columns[name]!;
      if (fields.any(
            (field) =>
                field['hidden'] != 0 || !expected.contains(field['name']),
          ) ||
          (version == _latest && fields.length != expected.length)) {
        throw invalid;
      }
    }
    if (!tables.containsAll(['app_settings', 'monthly_plans', 'day_types']) ||
        (version == _latest && tables.length != columns.length) ||
        db
            .select(
              "SELECT 1 FROM sqlite_schema WHERE type = 'trigger' LIMIT 1",
            )
            .isNotEmpty) {
      throw invalid;
    }
  }
}

void _disableTrustedSchema(Database db) {
  db.execute('PRAGMA trusted_schema = OFF');
}

// SQLite affinity permits values of a different runtime type than the column.
String _invalidValue(GeneratedColumn column) {
  final name = '"${column.$name}"';
  final invalid = switch (column.type) {
    DriftSqlType.string => "typeof($name) <> 'text'",
    DriftSqlType.bool => "typeof($name) <> 'integer' OR $name NOT IN (0, 1)",
    DriftSqlType.dateTime =>
      "typeof($name) <> 'integer' OR datetime($name, 'unixepoch') IS NULL",
    DriftSqlType.int => "typeof($name) <> 'integer'",
    _ => throw UnsupportedError('Unknown backup column type'),
  };
  return column.$nullable ? '($name IS NOT NULL AND ($invalid))' : invalid;
}

// Normalize the day as well as checking the format (e.g. 2027-02-29).
String _invalidDate(String field, {String? planId}) {
  final invalid =
      "$field < '0001-01-01' OR date($field, '+0 days') IS NOT $field";
  // Receipts and family repayments can legitimately span several months.
  if (planId == null) return '($invalid)';
  return '''
    ($field IS NOT NULL AND ($invalid OR substr($field, 1, 7) IS NOT (
      SELECT printf('%04d-%02d', year, month) FROM monthly_plans WHERE id = $planId
    )))
  ''';
}

const _expenseMonth =
    '(SELECT monthly_plan_id FROM expense_plans WHERE id = expense_plan_id)';
const _invalidMode =
    "COLLATE BINARY NOT IN ('offset', 'transfer', 'self_paid')";
const _invalidPayer = "COLLATE BINARY NOT IN ('self', 'family')";

final _invalidRows = {
  'monthly_plans':
      'year NOT BETWEEN 1 AND 9999 OR month NOT BETWEEN 1 AND 12 OR family_mode $_invalidMode',
  'calendar_weekdays': 'weekday NOT BETWEEN 1 AND 7',
  'calendar_days': _invalidDate('date', planId: 'monthly_plan_id'),
  'income_plans':
      '''
    kind COLLATE BINARY NOT IN ('daily', 'fixed', 'oneTime') OR
    amount_satang NOT BETWEEN 1 AND 9999999999 OR
    (kind <> 'daily' AND due_date IS NULL) OR
    (kind = 'daily' AND all_workdays = 0 AND NOT EXISTS (
      SELECT 1 FROM income_plan_day_types WHERE income_plan_id = income_plans.id
    )) OR
    ${_invalidDate('due_date', planId: 'monthly_plan_id')}
  ''',
  'income_receipts':
      '''
    amount_satang NOT BETWEEN 1 AND 9999999999 OR
    ${_invalidDate('received_date')}
  ''',
  'expense_plans': '''
    NOT EXISTS (
      SELECT 1 FROM expense_plan_versions WHERE expense_plan_id = expense_plans.id
    )
  ''',
  'expense_plan_versions':
      '''
    ${_invalidDate('effective_from', planId: _expenseMonth)} OR
    (is_active = 1 AND (
      kind IS NULL OR kind COLLATE BINARY NOT IN ('fixed', 'budget', 'oneTime') OR
      starts_on IS NULL OR ${_invalidDate('starts_on', planId: _expenseMonth)} OR
      ${_invalidDate('ends_on', planId: _expenseMonth)} OR ends_on < starts_on OR
      (kind = 'oneTime' AND ends_on IS NOT starts_on) OR
      (weekdays_mask & 254) IS NOT weekdays_mask OR weekdays_mask = 0 OR
      (default_satang IS NULL AND NOT EXISTS (
        SELECT 1 FROM expense_plan_rules WHERE version_id = expense_plan_versions.id
      )) OR
      (default_satang IS NOT NULL AND (
        default_satang NOT BETWEEN 1 AND 9999999999 OR
        default_payer IS NULL OR default_payer $_invalidPayer
      ))
    ))
  ''',
  'expense_plan_rules':
      'amount_satang NOT BETWEEN 1 AND 9999999999 OR payer $_invalidPayer',
  'expense_records':
      '''
    actual_satang NOT BETWEEN 0 AND 9999999999 OR
    payer $_invalidPayer OR ${_invalidDate('date', planId: 'monthly_plan_id')} OR
    (expense_plan_id IS NOT NULL AND monthly_plan_id IS NOT $_expenseMonth)
  ''',
  'family_mode_changes':
      "mode $_invalidMode OR ${_invalidDate('effective_from', planId: 'monthly_plan_id')}",
  'family_payments': "amount_satang <= 0 OR ${_invalidDate('date')}",
};
