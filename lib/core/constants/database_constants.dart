abstract final class DatabaseConstants {
  static const String databaseName = 'spendflow';

  static const int schemaVersion = 1;

  // Application settings keys.
  static const String languageKey = 'language';
  static const String currencyKey = 'currency';
  static const String themeModeKey = 'theme_mode';

  // Default settings.
  static const String defaultLanguage = 'th';
  static const String defaultCurrency = 'THB';
  static const String defaultThemeMode = 'light';

  // System day type codes.
  static const String officeDayCode = 'OFFICE';
  static const String wfhDayCode = 'WFH';
  static const String weekendDayCode = 'WEEKEND';
  static const String holidayDayCode = 'HOLIDAY';
  static const String leaveDayCode = 'LEAVE';
}
