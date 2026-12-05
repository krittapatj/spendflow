import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:spendflow/core/database/app_database.dart';
import 'package:spendflow/core/database/database_provider.dart';

void main() {
  group('Database Lifecycle', () {
    // Test 1
    test('Database supports queries before closing', () async {
      final database = AppDatabase.forTesting(NativeDatabase.memory());

      try {
        expect(await database.isHealthy(), isTrue);

        await database.appSettingsDao.setValue('lifecycle_test', 'active');

        expect(
          await database.appSettingsDao.getValue('lifecycle_test'),
          'active',
        );
      } finally {
        await database.close();
      }
    });

    // Test 2
    test('Closed database rejects new queries', () async {
      final database = AppDatabase.forTesting(NativeDatabase.memory());

      try {
        await database.isHealthy();
      } finally {
        await database.close();
      }

      await expectLater(
        Future<bool>.sync(database.isHealthy),
        throwsA(anything),
      );
    });

    // Test 3
    test('In-memory database instances are isolated', () async {
      final first = AppDatabase.forTesting(NativeDatabase.memory());

      final second = AppDatabase.forTesting(NativeDatabase.memory());

      try {
        await first.appSettingsDao.setValue('isolated_key', 'first_database');

        expect(
          await first.appSettingsDao.getValue('isolated_key'),
          'first_database',
        );

        expect(await second.appSettingsDao.getValue('isolated_key'), isNull);
      } finally {
        await first.close();
        await second.close();
      }
    });

    // Test 4
    test('Provider scope closes its owned test database', () async {
      final closed = Completer<void>();

      final container = ProviderContainer(
        overrides: [
          databaseProvider.overrideWith((ref) {
            final database = AppDatabase.forTesting(NativeDatabase.memory());

            ref.onDispose(() {
              unawaited(
                database.close().then<void>(
                  (_) {
                    closed.complete();
                  },
                  onError: (Object error, StackTrace stackTrace) {
                    closed.completeError(error, stackTrace);
                  },
                ),
              );
            });

            return database;
          }),
        ],
      );

      late AppDatabase database;

      try {
        database = container.read(databaseProvider);

        expect(await database.isHealthy(), isTrue);

        expect(identical(database, container.read(databaseProvider)), isTrue);
      } finally {
        container.dispose();

        await closed.future.timeout(const Duration(seconds: 5));
      }

      await expectLater(
        Future<bool>.sync(database.isHealthy),
        throwsA(anything),
      );
    });
  });
}
