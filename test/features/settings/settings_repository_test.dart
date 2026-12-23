import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendflow/core/database/app_database.dart';
import 'package:spendflow/features/calendar/data/calendar_repository.dart';
import 'package:spendflow/features/settings/data/settings_repository.dart';

void main() {
  test(
    'settings and a renamed expense category persist on reopening',
    () async {
      final temp = await Directory.systemTemp.createTemp('spendflow_settings_');
      addTearDown(() => temp.delete(recursive: true));
      final file = File('${temp.path}${Platform.pathSeparator}settings.sqlite');
      final first = AppDatabase.forTesting(NativeDatabase(file));
      try {
        final settings = SettingsRepository(first, CalendarRepository(first));
        await settings.savePreferences(payer: 'คุณพ่อ', startsOnSunday: true);
        await settings.saveCategory('ค่าเดินทาง');
        await settings.saveDayType('อบรม', isWorkDay: true, isActive: true);
        final catalog = await settings.loadCatalog();
        await settings.saveCategory(
          'เดินทาง',
          id: catalog.categories.single.id,
        );
        await settings.saveDayType(
          'สัมมนา',
          isWorkDay: true,
          isActive: false,
          row: catalog.dayTypes.singleWhere((row) => row.name == 'อบรม'),
        );
      } finally {
        await first.close();
      }

      final reopened = AppDatabase.forTesting(NativeDatabase(file));
      addTearDown(reopened.close);
      final settings = SettingsRepository(
        reopened,
        CalendarRepository(reopened),
      );
      final preferences = await settings.watchPreferences().first;
      expect(preferences.defaultPayer, 'คุณพ่อ');
      expect(preferences.weekStartsSunday, isTrue);
      final catalog = await settings.loadCatalog();
      expect(catalog.categories.single.name, 'เดินทาง');
      final type = catalog.dayTypes.singleWhere((row) => row.name == 'สัมมนา');
      expect(type.isWorkDay, isTrue);
      expect(type.isActive, isFalse);
    },
  );
}
