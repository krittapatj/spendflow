import 'package:spendflow/features/settings/presentation/providers/database_status_provider.dart';

const fakeDatabaseStatus = DatabaseStatus(
  isHealthy: true,
  foreignKeysEnabled: true,
  schemaVersion: 1,
  settingsCount: 3,
  dayTypesCount: 5,
  monthlyPlansCount: 0,
);
