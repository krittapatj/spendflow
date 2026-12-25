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
import 'package:spendflow/app/router/app_router.dart';
import 'package:spendflow/app/router/app_routes.dart';
import 'package:spendflow/app/router/router_provider.dart';
import 'package:spendflow/core/clock/clock_provider.dart';

import 'package:spendflow/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:spendflow/features/calendar/presentation/screens/calendar_screen.dart';
import 'package:spendflow/features/expense/presentation/screens/expenses_screen.dart';
import 'package:spendflow/features/reports/presentation/screens/reports_screen.dart';
import 'package:spendflow/features/settings/presentation/screens/settings_screen.dart';

import 'package:spendflow/features/monthly_plan/presentation/providers/selected_month_provider.dart';
import 'package:spendflow/shared/domain/value_objects/year_month.dart';
import 'package:spendflow/shared/widgets/route_error_screen.dart';

import '../../helpers/fake_app_clock.dart';

import 'package:spendflow/features/settings/presentation/providers/database_status_provider.dart';

import '../../helpers/fake_database_status.dart';

void main() {
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer(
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
        appClockProvider.overrideWithValue(FakeAppClock(DateTime(2026, 12, 5))),
        databaseStatusProvider.overrideWith((ref) async => fakeDatabaseStatus),
      ],
    );
  });

  tearDown(() {
    container.dispose();
  });

  Future<GoRouter> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const SpendFlowApp(),
      ),
    );

    await tester.pumpAndSettle();

    return container.read(routerProvider);
  }

  String currentPath(GoRouter router) {
    return router.routeInformationProvider.value.uri.path;
  }

  group('AppRouter', () {
    // Test 1
    testWidgets('Starts on the dashboard route', (tester) async {
      final router = await pumpApp(tester);

      expect(currentPath(router), AppRoutes.dashboard);

      expect(find.byType(DashboardScreen), findsOneWidget);
    });

    // Test 2
    testWidgets('Redirects root route to dashboard', (tester) async {
      final router = await pumpApp(tester);

      router.go(AppRoutes.root);

      await tester.pumpAndSettle();

      expect(currentPath(router), AppRoutes.dashboard);
    });

    // Tests 3-6
    final routeScreens = <String, Type>{
      AppRoutes.calendar: CalendarScreen,
      AppRoutes.expenses: ExpensesScreen,
      AppRoutes.reports: ReportsScreen,
      AppRoutes.settings: SettingsScreen,
    };

    for (final entry in routeScreens.entries) {
      testWidgets('Navigates to ${entry.key}', (tester) async {
        final router = await pumpApp(tester);

        router.go(entry.key);

        await tester.pumpAndSettle();

        expect(currentPath(router), entry.key);

        expect(find.byType(entry.value), findsOneWidget);
      });
    }

    // Test 7
    testWidgets('Shows error screen for an unknown route', (tester) async {
      final router = await pumpApp(tester);

      router.go('/unknown-route');

      await tester.pumpAndSettle();

      expect(find.byType(RouteErrorScreen), findsOneWidget);

      expect(find.text('/unknown-route'), findsOneWidget);
    });

    // Test 8
    testWidgets('Returns to dashboard from route error screen', (tester) async {
      final router = await pumpApp(tester);

      router.go('/invalid-route');

      await tester.pumpAndSettle();

      final homeButton = find.byKey(const Key('route_error_home_button'));

      await tester.ensureVisible(homeButton);
      await tester.pumpAndSettle();

      await tester.tap(homeButton);
      await tester.pumpAndSettle();

      expect(currentPath(router), AppRoutes.dashboard);

      expect(find.byType(RouteErrorScreen), findsNothing);

      expect(find.byType(DashboardScreen), findsOneWidget);
    });

    // Test 9
    testWidgets('Shares selected month between navigation branches', (
      tester,
    ) async {
      final router = await pumpApp(tester);

      container
          .read(selectedMonthProvider.notifier)
          .selectMonth(YearMonth(year: 2027, month: 1));

      await tester.pumpAndSettle();

      router.go(AppRoutes.calendar);

      await tester.pumpAndSettle();

      final monthLabel = tester.widget<Text>(
        find.byKey(const Key('selected_month_label')),
      );

      expect(monthLabel.data, 'มกราคม 2570');
    });

    // Test 10
    testWidgets('Keeps the same router when selected month changes', (
      tester,
    ) async {
      final originalRouter = await pumpApp(tester);

      container.read(selectedMonthProvider.notifier).nextMonth();

      await tester.pumpAndSettle();

      final currentRouter = container.read(routerProvider);

      expect(identical(originalRouter, currentRouter), isTrue);

      expect(currentPath(currentRouter), AppRoutes.dashboard);
    });

    // Test 11
    testWidgets('Supports named route navigation', (tester) async {
      final router = await pumpApp(tester);

      router.goNamed('reports');

      await tester.pumpAndSettle();

      expect(currentPath(router), AppRoutes.reports);

      expect(find.byType(ReportsScreen), findsOneWidget);
    });

    // Test 12
    testWidgets('Supports a custom initial location', (tester) async {
      final router = AppRouter.create(initialLocation: AppRoutes.settings);

      try {
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp.router(routerConfig: router),
          ),
        );

        await tester.pumpAndSettle();

        expect(currentPath(router), AppRoutes.settings);

        expect(find.byType(SettingsScreen), findsOneWidget);
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());

        router.dispose();
      }
    });
  });
}
