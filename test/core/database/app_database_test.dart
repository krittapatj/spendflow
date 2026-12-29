import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:spendflow/core/constants/database_constants.dart';
import 'package:spendflow/core/database/app_database.dart';
import 'package:spendflow/core/database/migrations/database_seeder.dart';

void main() {
  late AppDatabase database;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await database.close();
  });

  group('AppDatabase', () {
    // Test 1
    test('Opens database successfully', () async {
      expect(await database.isHealthy(), isTrue);
    });

    // Test 2
    test('Uses schema version 7', () async {
      expect(database.schemaVersion, 7);
      expect(await database.getDatabaseVersion(), 7);
    });

    // Test 3
    test('Enables foreign key enforcement', () async {
      expect(await database.isForeignKeysEnabled(), isTrue);
    });

    test('Restricts schema functions and overwrites deleted content', () async {
      for (final entry in {'trusted_schema': 0, 'secure_delete': 1}.entries) {
        final result = await database
            .customSelect('PRAGMA ${entry.key}')
            .getSingle();
        expect(result.read<int>(entry.key), entry.value);
      }
    });

    // Test 4
    test('Creates all application tables', () async {
      final tables = await database
          .customSelect(
            "SELECT name FROM sqlite_master "
            "WHERE type = 'table'",
          )
          .get();

      final names = tables.map((row) => row.read<String>('name')).toList();

      expect(
        names,
        containsAll([
          'app_settings',
          'monthly_plans',
          'day_types',
          'calendar_days',
          'calendar_weekdays',
        ]),
      );
    });

    // Test 5
    test('Seeds three default app settings', () async {
      final settings = await database.select(database.appSettings).get();

      expect(settings, hasLength(3));
    });

    // Test 6
    test('Seeds five system day types', () async {
      final dayTypes = await database.select(database.dayTypes).get();

      expect(dayTypes, hasLength(5));

      expect(dayTypes.every((item) => item.isSystem), isTrue);
    });

    // Test 7
    test('Office and WFH are work days', () async {
      final workDays = await (database.select(
        database.dayTypes,
      )..where((table) => table.isWorkDay.equals(true))).get();

      expect(workDays, hasLength(2));

      expect(
        workDays.map((item) => item.code),
        unorderedEquals([
          DatabaseConstants.officeDayCode,
          DatabaseConstants.wfhDayCode,
        ]),
      );
    });

    // Test 8
    test('Does not create sample monthly plans', () async {
      final plans = await database.select(database.monthlyPlans).get();

      expect(plans, isEmpty);
    });

    // Test 9
    test('Seeder does not duplicate data', () async {
      await database.isHealthy();

      await DatabaseSeeder.seed(database);
      await DatabaseSeeder.seed(database);

      final settings = await database.select(database.appSettings).get();

      final dayTypes = await database.select(database.dayTypes).get();

      expect(settings, hasLength(3));
      expect(dayTypes, hasLength(5));
    });

    // Test 10
    test('Seeder preserves existing setting values', () async {
      await database.appSettingsDao.setValue(
        DatabaseConstants.languageKey,
        'en',
      );

      await DatabaseSeeder.seed(database);

      expect(
        await database.appSettingsDao.getValue(DatabaseConstants.languageKey),
        'en',
      );
    });

    // Test 11
    test('Inserts a valid monthly plan', () async {
      final id = await database
          .into(database.monthlyPlans)
          .insert(MonthlyPlansCompanion.insert(year: 2026, month: 12));

      final plan = await (database.select(
        database.monthlyPlans,
      )..where((table) => table.id.equals(id))).getSingle();

      expect(plan.year, 2026);
      expect(plan.month, 12);
    });

    // Test 12
    test('Rejects duplicate monthly plans', () async {
      final plan = MonthlyPlansCompanion.insert(year: 2026, month: 12);

      await database.into(database.monthlyPlans).insert(plan);

      await expectLater(
        database.into(database.monthlyPlans).insert(plan),
        throwsA(isA<Exception>()),
      );

      final plans = await database.select(database.monthlyPlans).get();

      expect(plans, hasLength(1));
    });

    // Test 13
    test('Rejects an invalid month', () async {
      await expectLater(
        database
            .into(database.monthlyPlans)
            .insert(MonthlyPlansCompanion.insert(year: 2026, month: 13)),
        throwsA(isA<Exception>()),
      );
    });

    // Test 14
    test('Rejects an invalid year', () async {
      await expectLater(
        database
            .into(database.monthlyPlans)
            .insert(MonthlyPlansCompanion.insert(year: 0, month: 12)),
        throwsA(isA<Exception>()),
      );
    });

    // Test 15
    test('Supports different monthly plans', () async {
      await database
          .into(database.monthlyPlans)
          .insert(MonthlyPlansCompanion.insert(year: 2026, month: 12));

      await database
          .into(database.monthlyPlans)
          .insert(MonthlyPlansCompanion.insert(year: 2027, month: 1));

      final plans = await database.select(database.monthlyPlans).get();

      expect(plans, hasLength(2));
    });

    // Test 16
    test('Supports custom day types', () async {
      await database
          .into(database.dayTypes)
          .insert(DayTypesCompanion.insert(code: 'CUSTOM', name: 'วันพิเศษ'));

      final dayType = await (database.select(
        database.dayTypes,
      )..where((table) => table.code.equals('CUSTOM'))).getSingle();

      expect(dayType.name, 'วันพิเศษ');
      expect(dayType.isSystem, isFalse);
      expect(dayType.isActive, isTrue);
    });

    // Test 17
    test('Rejects duplicate day type codes', () async {
      await expectLater(
        database
            .into(database.dayTypes)
            .insert(
              DayTypesCompanion.insert(
                code: DatabaseConstants.officeDayCode,
                name: 'Duplicate Office',
              ),
            ),
        throwsA(isA<Exception>()),
      );
    });

    // Test 18
    test('Rolls back failed transactions', () async {
      await database.isHealthy();

      await expectLater(
        database.transaction(() async {
          await database
              .into(database.monthlyPlans)
              .insert(MonthlyPlansCompanion.insert(year: 2026, month: 12));

          throw StateError('Simulated failure');
        }),
        throwsA(isA<StateError>()),
      );

      final plans = await database.select(database.monthlyPlans).get();

      expect(plans, isEmpty);
    });

    // Test 19
    test('Commits successful transactions', () async {
      await database.transaction(() async {
        await database
            .into(database.monthlyPlans)
            .insert(MonthlyPlansCompanion.insert(year: 2026, month: 12));

        await database.appSettingsDao.setValue('transaction_test', 'success');
      });

      final plans = await database.select(database.monthlyPlans).get();

      expect(plans, hasLength(1));

      expect(
        await database.appSettingsDao.getValue('transaction_test'),
        'success',
      );
    });

    // Test 20
    test('Rejects invalid foreign key references', () async {
      await database.isHealthy();

      await database.customStatement(
        'CREATE TEMP TABLE fk_test_parent ('
        'id INTEGER PRIMARY KEY'
        ')',
      );

      await database.customStatement(
        'CREATE TEMP TABLE fk_test_child ('
        'id INTEGER PRIMARY KEY, '
        'parent_id INTEGER NOT NULL '
        'REFERENCES fk_test_parent(id)'
        ')',
      );

      await expectLater(
        database.customStatement(
          'INSERT INTO fk_test_child '
          '(id, parent_id) VALUES (1, 999)',
        ),
        throwsA(isA<Exception>()),
      );
    });
  });
}
