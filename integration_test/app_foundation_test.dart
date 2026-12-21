import 'dart:io';

import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';

import 'package:spendflow/app/app.dart';
import 'package:spendflow/app/router/app_routes.dart';
import 'package:spendflow/app/router/router_provider.dart';
import 'package:spendflow/core/constants/database_constants.dart';
import 'package:spendflow/core/database/app_database.dart';
import 'package:spendflow/core/database/database_provider.dart';
import 'package:spendflow/features/monthly_plan/presentation/providers/selected_month_provider.dart';
import 'package:spendflow/features/settings/presentation/providers/database_status_provider.dart';
import 'package:spendflow/shared/domain/value_objects/year_month.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpUntil(WidgetTester tester, bool Function() condition) async {
    const interval = Duration(milliseconds: 100);

    for (var attempt = 0; attempt < 150; attempt++) {
      await tester.pump(interval);

      if (condition()) {
        return;
      }
    }

    fail('Timed out waiting for application state.');
  }

  group('SpendFlow Foundation Integration', () {
    // Test 1
    testWidgets('Production database opens on Android', (tester) async {
      final database = AppDatabase();

      try {
        expect(await database.isHealthy(), isTrue);

        expect(await database.getDatabaseVersion(), database.schemaVersion);

        expect(await database.isForeignKeysEnabled(), isTrue);
      } finally {
        await database.close();
      }
    });

    // Test 2
    testWidgets('Application navigation and real database status', (
      tester,
    ) async {
      final database = AppDatabase.forTesting(NativeDatabase.memory());

      final container = ProviderContainer(
        overrides: [databaseProvider.overrideWithValue(database)],
      );

      try {
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const SpendFlowApp(),
          ),
        );

        await tester.pumpAndSettle();

        final router = container.read(routerProvider);

        expect(
          router.routerDelegate.currentConfiguration.uri.path,
          AppRoutes.dashboard,
        );

        final selectedMonth = YearMonth(year: 2027, month: 1);

        container
            .read(selectedMonthProvider.notifier)
            .selectMonth(selectedMonth);

        await tester.pumpAndSettle();

        const destinations = <String, String>{
          'nav_calendar': AppRoutes.calendar,
          'nav_expenses': AppRoutes.expenses,
          'nav_reports': AppRoutes.reports,
          'nav_settings': AppRoutes.settings,
        };

        for (final entry in destinations.entries) {
          await tester.tap(find.byKey(Key(entry.key)));

          if (entry.value == AppRoutes.settings) {
            await pumpUntil(tester, () {
              final status = container.read(databaseStatusProvider);

              return !status.isLoading;
            });
          }

          await tester.pumpAndSettle();

          expect(
            router.routerDelegate.currentConfiguration.uri.path,
            entry.value,
          );

          expect(container.read(selectedMonthProvider), selectedMonth);
        }

        final status = await container.read(databaseStatusProvider.future);

        expect(status.isHealthy, isTrue);
        expect(status.foreignKeysEnabled, isTrue);
        expect(status.schemaVersion, DatabaseConstants.schemaVersion);
        expect(status.settingsCount, 3);
        expect(status.dayTypesCount, 5);
        expect(status.monthlyPlansCount, 0);

        final readyLabel = find.text('พร้อมใช้งาน');

        final settingsScrollable = find
            .descendant(
              of: find.byType(ListView),
              matching: find.byType(Scrollable),
            )
            .first;

        await tester.scrollUntilVisible(
          readyLabel,
          200,
          scrollable: settingsScrollable,
        );

        await tester.ensureVisible(readyLabel);
        await tester.pumpAndSettle();

        expect(readyLabel, findsOneWidget);

        await tester.tap(find.byKey(const Key('nav_dashboard')));

        await tester.pumpAndSettle();

        expect(
          router.routerDelegate.currentConfiguration.uri.path,
          AppRoutes.dashboard,
        );

        expect(container.read(selectedMonthProvider), selectedMonth);

        expect(tester.takeException(), isNull);
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());

        await tester.pumpAndSettle();

        container.dispose();

        await database.close();
      }
    });

    // Test 3
    testWidgets('SQLite persists data on Android storage', (tester) async {
      final cacheDirectory = await getTemporaryDirectory();

      final directory = await cacheDirectory.createTemp(
        'spendflow_integration_',
      );

      final file = File(
        '${directory.path}'
        '${Platform.pathSeparator}'
        'integration.sqlite',
      );

      AppDatabase? database;

      try {
        database = AppDatabase.forTesting(NativeDatabase(file));

        await database.appSettingsDao.setValue(
          'integration_test',
          'android_persistence',
        );

        await database
            .into(database.monthlyPlans)
            .insert(MonthlyPlansCompanion.insert(year: 2026, month: 12));

        await database.close();
        database = null;

        expect(await file.exists(), isTrue);

        database = AppDatabase.forTesting(NativeDatabase(file));

        expect(
          await database.appSettingsDao.getValue('integration_test'),
          'android_persistence',
        );

        final plans = await database.select(database.monthlyPlans).get();

        expect(plans, hasLength(1));
        expect(plans.single.year, 2026);
        expect(plans.single.month, 12);

        expect(await database.isForeignKeysEnabled(), isTrue);
      } finally {
        try {
          await database?.close();
        } finally {
          if (await directory.exists()) {
            await directory.delete(recursive: true);
          }
        }
      }
    });
  });
}
