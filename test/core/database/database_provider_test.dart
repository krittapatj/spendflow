import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:spendflow/core/database/app_database.dart';
import 'package:spendflow/core/database/database_provider.dart';
import 'package:spendflow/features/settings/presentation/providers/database_status_provider.dart';

void main() {
  late AppDatabase database;
  late ProviderContainer container;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());

    container = ProviderContainer(
      overrides: [databaseProvider.overrideWithValue(database)],
    );
  });

  tearDown(() async {
    container.dispose();

    await database.close();
  });

  group('Database Providers', () {
    // Test 1
    test('Provides the overridden test database', () {
      expect(identical(container.read(databaseProvider), database), isTrue);
    });

    // Test 2
    test('Reuses the same database instance', () {
      final first = container.read(databaseProvider);
      final second = container.read(databaseProvider);

      expect(identical(first, second), isTrue);
    });

    // Test 3
    test('Provides AppSettingsDao', () {
      final dao = container.read(appSettingsDaoProvider);

      expect(identical(dao, database.appSettingsDao), isTrue);
    });

    // Test 4
    test('Reads settings through DAO provider', () async {
      final dao = container.read(appSettingsDaoProvider);

      expect(await dao.getValue('language'), 'th');
    });

    // Test 5
    test('Reports a healthy database', () async {
      final status = await container.read(databaseStatusProvider.future);

      expect(status.isHealthy, isTrue);
      expect(status.foreignKeysEnabled, isTrue);
      expect(status.schemaVersion, 1);
      expect(status.settingsCount, 3);
      expect(status.dayTypesCount, 5);
      expect(status.monthlyPlansCount, 0);
    });

    // Test 6
    test('Refreshes database status', () async {
      final first = await container.read(databaseStatusProvider.future);

      expect(first.settingsCount, 3);

      await database.appSettingsDao.setValue('new_setting', 'value');

      container.invalidate(databaseStatusProvider);

      final updated = await container.read(databaseStatusProvider.future);

      expect(updated.settingsCount, 4);
    });
  });
}
