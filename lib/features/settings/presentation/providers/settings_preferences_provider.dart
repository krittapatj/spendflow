import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spendflow/core/database/database_provider.dart';
import 'package:spendflow/features/calendar/presentation/calendar_providers.dart';
import 'package:spendflow/features/settings/data/settings_repository.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepository(
    ref.watch(databaseProvider),
    ref.watch(calendarRepositoryProvider),
  );
});

final appPreferencesProvider = StreamProvider.autoDispose<AppPreferences>(
  (ref) => ref.watch(settingsRepositoryProvider).watchPreferences(),
);

final settingsCatalogProvider = FutureProvider.autoDispose<SettingsCatalog>(
  (ref) => ref.watch(settingsRepositoryProvider).loadCatalog(),
);
