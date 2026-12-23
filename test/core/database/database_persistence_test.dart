import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:spendflow/core/database/app_database.dart';

void main() {
  late Directory temporaryDirectory;
  late File databaseFile;

  AppDatabase? database;

  AppDatabase openDatabase() {
    return AppDatabase.forTesting(NativeDatabase(databaseFile));
  }

  Future<void> reopenDatabase() async {
    await database?.close();

    database = null;
    database = openDatabase();
  }

  setUp(() async {
    temporaryDirectory = await Directory.systemTemp.createTemp(
      'spendflow_persistence_',
    );

    databaseFile = File(
      '${temporaryDirectory.path}'
      '${Platform.pathSeparator}'
      'spendflow_test.sqlite',
    );

    database = openDatabase();
  });

  tearDown(() async {
    try {
      await database?.close();
    } finally {
      database = null;

      if (await temporaryDirectory.exists()) {
        await temporaryDirectory.delete(recursive: true);
      }
    }
  });

  group('Database Persistence', () {
    // Test 1
    test('Creates a physical SQLite database file', () async {
      expect(await database!.isHealthy(), isTrue);

      expect(await databaseFile.exists(), isTrue);
      expect(await databaseFile.length(), greaterThan(0));
    });

    // Test 2
    test('Preserves settings after reopening database', () async {
      await database!.appSettingsDao.setValue(
        'persistence_test',
        'saved_value',
      );

      await reopenDatabase();

      final value = await database!.appSettingsDao.getValue('persistence_test');

      expect(value, 'saved_value');
    });

    // Test 3
    test('Preserves monthly plans after reopening', () async {
      final id = await database!
          .into(database!.monthlyPlans)
          .insert(MonthlyPlansCompanion.insert(year: 2026, month: 12));

      await reopenDatabase();

      final plans = await database!.select(database!.monthlyPlans).get();

      expect(plans, hasLength(1));
      expect(plans.single.id, id);
      expect(plans.single.year, 2026);
      expect(plans.single.month, 12);
    });

    // Test 4
    test('Does not duplicate seed data after reopening', () async {
      await database!.appSettingsDao.setValue('language', 'en');

      await reopenDatabase();
      await database!.isHealthy();

      await reopenDatabase();

      final settings = await database!.select(database!.appSettings).get();

      final dayTypes = await database!.select(database!.dayTypes).get();

      expect(settings, hasLength(3));
      expect(dayTypes, hasLength(5));

      expect(await database!.appSettingsDao.getValue('language'), 'en');
    });

    // Test 5
    test('Preserves schema and enables foreign keys '
        'after reopening', () async {
      await database!.isHealthy();

      await reopenDatabase();

      expect(await database!.getDatabaseVersion(), 3);

      expect(await database!.isForeignKeysEnabled(), isTrue);
    });
  });
}
