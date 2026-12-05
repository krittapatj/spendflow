import 'package:drift/drift.dart';

import 'package:spendflow/core/database/app_database.dart';
import 'package:spendflow/core/database/migrations/database_seeder.dart';

abstract final class DatabaseMigrations {
  static MigrationStrategy create(AppDatabase database) {
    return MigrationStrategy(
      onCreate: (migrator) async {
        await migrator.createAll();

        await DatabaseSeeder.seed(database);
      },

      onUpgrade: (migrator, from, to) async {
        // Future schema migrations will be added here.
        if (from == to) {
          return;
        }

        throw UnsupportedError('Unsupported database migration: $from -> $to');
      },

      beforeOpen: (details) async {
        await database.customStatement('PRAGMA foreign_keys = ON');
      },
    );
  }
}
