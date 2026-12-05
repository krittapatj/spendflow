import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:spendflow/core/database/database_provider.dart';

final class DatabaseStatus {
  final bool isHealthy;
  final bool foreignKeysEnabled;
  final int schemaVersion;
  final int settingsCount;
  final int dayTypesCount;
  final int monthlyPlansCount;

  const DatabaseStatus({
    required this.isHealthy,
    required this.foreignKeysEnabled,
    required this.schemaVersion,
    required this.settingsCount,
    required this.dayTypesCount,
    required this.monthlyPlansCount,
  });
}

final databaseStatusProvider = FutureProvider<DatabaseStatus>((ref) async {
  final database = ref.watch(databaseProvider);

  final isHealthy = await database.isHealthy();

  final foreignKeysEnabled = await database.isForeignKeysEnabled();

  final schemaVersion = await database.getDatabaseVersion();

  final settings = await database.select(database.appSettings).get();

  final dayTypes = await database.select(database.dayTypes).get();

  final monthlyPlans = await database.select(database.monthlyPlans).get();

  return DatabaseStatus(
    isHealthy: isHealthy,
    foreignKeysEnabled: foreignKeysEnabled,
    schemaVersion: schemaVersion,
    settingsCount: settings.length,
    dayTypesCount: dayTypes.length,
    monthlyPlansCount: monthlyPlans.length,
  );
});
