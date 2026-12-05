import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:spendflow/core/constants/database_constants.dart';
import 'package:spendflow/core/database/app_database.dart';
import 'package:spendflow/core/database/daos/app_settings_dao.dart';

void main() {
  late AppDatabase database;
  late AppSettingsDao dao;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());

    dao = database.appSettingsDao;
  });

  tearDown(() async {
    await database.close();
  });

  group('AppSettingsDao', () {
    // Test 1
    test('Reads default settings', () async {
      expect(await dao.getValue(DatabaseConstants.languageKey), 'th');

      expect(await dao.getValue(DatabaseConstants.currencyKey), 'THB');
    });

    // Test 2
    test('Returns all settings', () async {
      final settings = await dao.getAll();

      expect(settings, hasLength(3));
    });

    // Test 3
    test('Returns null for missing settings', () async {
      expect(await dao.getValue('missing_key'), isNull);
    });

    // Test 4
    test('Creates a new setting', () async {
      await dao.setValue('test_setting', 'test_value');

      expect(await dao.getValue('test_setting'), 'test_value');
    });

    // Test 5
    test('Updates an existing setting', () async {
      await dao.setValue(DatabaseConstants.languageKey, 'en');

      expect(await dao.getValue(DatabaseConstants.languageKey), 'en');
    });

    // Test 6
    test('Upsert does not duplicate settings', () async {
      await dao.setValue('test_key', 'first');
      await dao.setValue('test_key', 'second');

      final settings = await dao.getAll();

      expect(settings, hasLength(4));

      expect(await dao.getValue('test_key'), 'second');
    });

    // Test 7
    test('Deletes a setting', () async {
      await dao.setValue('test_key', 'value');

      final deleted = await dao.deleteByKey('test_key');

      expect(deleted, 1);
      expect(await dao.getValue('test_key'), isNull);
    });

    // Test 8
    test('Returns zero when deleting missing setting', () async {
      expect(await dao.deleteByKey('missing_key'), 0);
    });

    // Test 9
    test('Rejects empty setting keys', () async {
      await expectLater(dao.setValue('   ', 'value'), throwsArgumentError);
    });

    // Test 10
    test('Rejects keys longer than 100 characters', () async {
      final longKey = List.filled(101, 'a').join();

      await expectLater(dao.setValue(longKey, 'value'), throwsArgumentError);
    });

    // Test 11
    test('Watches setting changes', () async {
      await dao.setValue('watch_key', 'initial');

      final initialReceived = Completer<void>();

      final values = <String?>[];

      final subscription = dao.watchValue('watch_key').listen((value) {
        values.add(value);

        if (!initialReceived.isCompleted) {
          initialReceived.complete();
        }
      });

      try {
        await initialReceived.future;

        final updated = dao
            .watchValue('watch_key')
            .firstWhere((value) => value == 'updated');

        await dao.setValue('watch_key', 'updated');

        expect(await updated, 'updated');
        expect(values.first, 'initial');
      } finally {
        await subscription.cancel();
      }
    });

    // Test 12
    test('WatchAll emits updated settings', () async {
      final initial = await dao.watchAll().first;

      expect(initial, hasLength(3));

      final updated = dao.watchAll().firstWhere(
        (settings) => settings.length == 4,
      );

      await dao.setValue('new_setting', 'value');

      expect(await updated, hasLength(4));
    });
  });
}
