import 'package:spendflow/features/expense/presentation/expense_tracking_providers.dart';
import 'package:spendflow/features/settings/data/settings_repository.dart';
import 'package:spendflow/features/settings/presentation/providers/settings_preferences_provider.dart';
import 'package:spendflow/features/reports/presentation/report_provider.dart';
import 'package:spendflow/features/dashboard/presentation/providers/dashboard_overview_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:spendflow/app/app.dart';
import 'package:spendflow/app/router/router_provider.dart';
import 'package:spendflow/core/clock/clock_provider.dart';
import 'package:spendflow/features/settings/presentation/providers/database_status_provider.dart';

import 'fake_app_clock.dart';
import 'fake_database_status.dart';

final class FoundationTestApp {
  final ProviderContainer container;

  FoundationTestApp()
    : container = ProviderContainer(
        overrides: [
          appPreferencesProvider.overrideWith(
            (ref) => Stream.value(AppPreferences.defaults),
          ),
          reportProvider.overrideWith((ref, range) async => null),
          expenseLedgerProvider.overrideWith(
            (ref, month) async => (
              monthlyPlanId: null,
              familyHistory: null,
              lines: const <Never>[],
              categories: const <String>[],
            ),
          ),
          dashboardOverviewProvider.overrideWith((ref, month) async => null),
          appClockProvider.overrideWithValue(
            FakeAppClock(DateTime(2026, 12, 5)),
          ),
          databaseStatusProvider.overrideWith(
            (ref) async => fakeDatabaseStatus,
          ),
        ],
      );

  GoRouter get router => container.read(routerProvider);

  String get currentPath => router.routerDelegate.currentConfiguration.uri.path;

  Future<void> pump(WidgetTester tester) async {
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const SpendFlowApp(),
      ),
    );

    await tester.pumpAndSettle();
  }

  Future<void> tapDestination(WidgetTester tester, String key) async {
    final destination = find.byKey(Key(key));

    expect(destination, findsOneWidget);

    await tester.tap(destination);
    await tester.pumpAndSettle();
  }

  Future<void> navigate(WidgetTester tester, String path) async {
    router.go(path);

    await tester.pumpAndSettle();
  }

  Future<void> dispose(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());

    await tester.pumpAndSettle();

    container.dispose();
  }
}
