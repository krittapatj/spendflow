import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendflow/core/database/app_database.dart';
import 'package:spendflow/core/errors/app_exception.dart';
import 'package:spendflow/features/settings/data/backup_repository.dart';

void main() {
  test(
    'restores and upgrades a v6 snapshot without modifying the source file',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'spendflow_backup_v6_',
      );
      addTearDown(() => directory.delete(recursive: true));
      final source = File(
        '${directory.path}${Platform.pathSeparator}v6.sqlite',
      );
      final old = AppDatabase.forTesting(NativeDatabase(source));
      try {
        await old.appSettingsDao.setValue('old_backup', 'preserved');
        await old.customStatement('DROP TABLE family_payments');
        await old.customStatement('DROP TABLE family_mode_changes');
        await old.customStatement(
          'ALTER TABLE income_plans DROP COLUMN is_family_support',
        );
        await old.customStatement('PRAGMA user_version = 6');
      } finally {
        await old.close();
      }

      final current = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(current.close);
      final backup = BackupRepository(current);
      await backup.restoreFrom(source);
      expect(await current.appSettingsDao.getValue('old_backup'), 'preserved');
      expect(await current.getDatabaseVersion(), 7);
      expect(await backup.inspect(source), 6);
    },
  );

  test('backup restore replaces data, rejects an invalid file and can reset defaults', () async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(database.close);
    final directory = await Directory.systemTemp.createTemp(
      'spendflow_backup_test_',
    );
    addTearDown(() => directory.delete(recursive: true));
    final backup = BackupRepository(database);
    final snapshot = File(
      '${directory.path}${Platform.pathSeparator}snapshot.sqlite',
    );
    final corrupt = File(
      '${directory.path}${Platform.pathSeparator}corrupt.sqlite',
    );

    final planId = await database
        .into(database.monthlyPlans)
        .insert(MonthlyPlansCompanion.insert(year: 2027, month: 2));
    await database
        .into(database.expenseRecords)
        .insert(
          ExpenseRecordsCompanion.insert(
            monthlyPlanId: planId,
            date: '2027-02-01',
            name: 'รถโดยสาร',
            category: 'เดินทาง',
            actualSatang: 5000,
            payer: 'self',
          ),
        );
    await backup.exportTo(snapshot);
    expect(await backup.inspect(snapshot), database.schemaVersion);
    await database.appSettingsDao.setValue('restore_test', 'added later');

    await corrupt.writeAsString('not a SQLite backup');
    await expectLater(
      backup.restoreFrom(corrupt),
      throwsA(isA<AppException>()),
    );
    expect(
      await database.appSettingsDao.getValue('restore_test'),
      'added later',
    );
    expect(
      (await database.select(database.expenseRecords).getSingle()).actualSatang,
      5000,
    );

    await backup.restoreFrom(snapshot);
    expect(await database.appSettingsDao.getValue('restore_test'), isNull);
    expect(
      (await database.select(database.expenseRecords).getSingle()).actualSatang,
      5000,
    );
    expect(await database.isForeignKeysEnabled(), isTrue);

    await backup.reset();
    expect(await database.select(database.monthlyPlans).get(), isEmpty);
    expect(await database.select(database.expenseRecords).get(), isEmpty);
    expect(await database.select(database.dayTypes).get(), hasLength(5));
    expect(await database.select(database.appSettings).get(), hasLength(3));
  });
}
