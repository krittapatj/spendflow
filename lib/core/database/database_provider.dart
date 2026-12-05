import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:spendflow/core/database/app_database.dart';
import 'package:spendflow/core/database/daos/app_settings_dao.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();

  ref.onDispose(() {
    unawaited(database.close());
  });

  return database;
});

final appSettingsDaoProvider = Provider<AppSettingsDao>((ref) {
  final database = ref.watch(databaseProvider);

  return database.appSettingsDao;
});
