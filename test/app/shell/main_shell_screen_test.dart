import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:spendflow/app/app.dart';
import 'package:spendflow/app/router/app_routes.dart';
import 'package:spendflow/app/router/router_provider.dart';
import 'package:spendflow/app/shell/app_bottom_navigation.dart';
import 'package:spendflow/app/shell/main_shell_screen.dart';
import 'package:spendflow/app/theme/theme_preview_screen.dart';
import 'package:spendflow/core/clock/clock_provider.dart';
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

  Future<void> tapDestination(WidgetTester tester, String key) async {
    await tester.tap(find.byKey(Key(key)));

    await tester.pumpAndSettle();
  }

  String currentPath(GoRouter router) {
    return router.routeInformationProvider.value.uri.path;
  }

  int selectedIndex(WidgetTester tester) {
    return tester
        .widget<NavigationBar>(find.byKey(const Key('app_bottom_navigation')))
        .selectedIndex;
  }

  group('MainShellScreen', () {
    // Test 1
    testWidgets('Displays the main application shell', (tester) async {
      await pumpApp(tester);

      expect(find.byType(MainShellScreen), findsOneWidget);

      expect(find.byType(AppBottomNavigation), findsOneWidget);
    });

    // Test 2
    testWidgets('Displays all five navigation destinations', (tester) async {
      await pumpApp(tester);

      expect(find.byType(NavigationDestination), findsNWidgets(5));

      expect(find.byKey(const Key('nav_dashboard')), findsOneWidget);

      expect(find.byKey(const Key('nav_calendar')), findsOneWidget);

      expect(find.byKey(const Key('nav_expenses')), findsOneWidget);

      expect(find.byKey(const Key('nav_reports')), findsOneWidget);

      expect(find.byKey(const Key('nav_settings')), findsOneWidget);
    });

    // Test 3
    testWidgets('Selects dashboard by default', (tester) async {
      final router = await pumpApp(tester);

      expect(selectedIndex(tester), 0);

      expect(currentPath(router), AppRoutes.dashboard);
    });

    // Test 4
    testWidgets('Navigates to calendar from bottom navigation', (tester) async {
      final router = await pumpApp(tester);

      await tapDestination(tester, 'nav_calendar');

      expect(selectedIndex(tester), 1);

      expect(currentPath(router), AppRoutes.calendar);
    });

    // Test 5
    testWidgets('Navigates to expenses from bottom navigation', (tester) async {
      final router = await pumpApp(tester);

      await tapDestination(tester, 'nav_expenses');

      expect(selectedIndex(tester), 2);

      expect(currentPath(router), AppRoutes.expenses);
    });

    // Test 6
    testWidgets('Navigates to reports from bottom navigation', (tester) async {
      final router = await pumpApp(tester);

      await tapDestination(tester, 'nav_reports');

      expect(selectedIndex(tester), 3);

      expect(currentPath(router), AppRoutes.reports);
    });

    // Test 7
    testWidgets('Navigates to settings from bottom navigation', (tester) async {
      final router = await pumpApp(tester);

      await tapDestination(tester, 'nav_settings');

      expect(selectedIndex(tester), 4);

      expect(currentPath(router), AppRoutes.settings);
    });

    // Test 8
    testWidgets('Returns to dashboard from another branch', (tester) async {
      final router = await pumpApp(tester);

      await tapDestination(tester, 'nav_settings');

      await tapDestination(tester, 'nav_dashboard');

      expect(selectedIndex(tester), 0);

      expect(currentPath(router), AppRoutes.dashboard);

      expect(find.byType(ThemePreviewScreen), findsOneWidget);
    });

    // Test 9
    testWidgets('Synchronizes selected index with programmatic navigation', (
      tester,
    ) async {
      final router = await pumpApp(tester);

      router.go(AppRoutes.reports);

      await tester.pumpAndSettle();

      expect(selectedIndex(tester), 3);

      router.go(AppRoutes.calendar);

      await tester.pumpAndSettle();

      expect(selectedIndex(tester), 1);
    });

    // Test 10

    // Test 10
    testWidgets('Preserves selected month across navigation branches', (
      tester,
    ) async {
      await pumpApp(tester);

      container
          .read(selectedMonthProvider.notifier)
          .selectMonth(YearMonth(year: 2027, month: 1));

      await tester.pumpAndSettle();

      await tapDestination(tester, 'nav_calendar');

      final monthLabel = tester.widget<Text>(
        find.byKey(const Key('selected_month_label')),
      );

      expect(monthLabel.data, 'มกราคม 2570');

      await tapDestination(tester, 'nav_dashboard');

      expect(
        container.read(selectedMonthProvider),
        YearMonth(year: 2027, month: 1),
      );
    });

    // Test 11

    // Test 11
    testWidgets('Preserves dashboard text field state across branches', (
      tester,
    ) async {
      await pumpApp(tester);

      final dashboard = find.byType(ThemePreviewScreen);

      final amountField = find.descendant(
        of: dashboard,
        matching: find.byType(TextField),
      );

      final dashboardScrollable = find
          .descendant(of: dashboard, matching: find.byType(Scrollable))
          .first;

      await tester.scrollUntilVisible(
        amountField,
        200,
        scrollable: dashboardScrollable,
      );

      await tester.ensureVisible(amountField);
      await tester.pumpAndSettle();

      expect(amountField, findsOneWidget);

      await tester.enterText(amountField, '125.50');

      FocusManager.instance.primaryFocus?.unfocus();

      await tester.pumpAndSettle();

      // Switch to calendar.
      await tapDestination(tester, 'nav_calendar');

      expect(selectedIndex(tester), 1);

      // Return to dashboard.
      await tapDestination(tester, 'nav_dashboard');

      expect(selectedIndex(tester), 0);

      await tester.scrollUntilVisible(
        amountField,
        200,
        scrollable: dashboardScrollable,
      );

      await tester.ensureVisible(amountField);
      await tester.pumpAndSettle();

      expect(amountField, findsOneWidget);

      final editableText = tester.widget<EditableText>(
        find.descendant(of: amountField, matching: find.byType(EditableText)),
      );

      expect(editableText.controller.text, '125.50');
    });

    // Test 12
    testWidgets('Keeps navigation stable when selected tab is tapped again', (
      tester,
    ) async {
      final router = await pumpApp(tester);

      await tapDestination(tester, 'nav_calendar');

      await tapDestination(tester, 'nav_calendar');

      expect(selectedIndex(tester), 1);

      expect(currentPath(router), AppRoutes.calendar);

      expect(find.byType(MainShellScreen), findsOneWidget);
    });

    // Test 13
    testWidgets('Hides bottom navigation on route error screen', (
      tester,
    ) async {
      final router = await pumpApp(tester);

      router.go('/unknown-route');

      await tester.pumpAndSettle();

      expect(find.byType(RouteErrorScreen), findsOneWidget);

      expect(find.byType(AppBottomNavigation), findsNothing);

      await tester.tap(find.byKey(const Key('route_error_home_button')));

      await tester.pumpAndSettle();

      expect(find.byType(AppBottomNavigation), findsOneWidget);

      expect(selectedIndex(tester), 0);
    });

    // Test 14
    testWidgets('Restores branch navigation stack and resets on reselection', (
      tester,
    ) async {
      final testRouter = GoRouter(
        initialLocation: '/dashboard',
        routes: [
          StatefulShellRoute.indexedStack(
            builder: (context, state, navigationShell) {
              return MainShellScreen(navigationShell: navigationShell);
            },
            branches: [
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: '/dashboard',
                    builder: (context, state) {
                      return const Scaffold(
                        body: Center(child: Text('Dashboard Root')),
                      );
                    },
                    routes: [
                      GoRoute(
                        path: 'details',
                        builder: (context, state) {
                          return const Scaffold(
                            body: Center(child: Text('Dashboard Details')),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
              for (final path in [
                '/calendar',
                '/expenses',
                '/reports',
                '/settings',
              ])
                StatefulShellBranch(
                  routes: [
                    GoRoute(
                      path: path,
                      builder: (context, state) {
                        return Scaffold(body: Center(child: Text(path)));
                      },
                    ),
                  ],
                ),
            ],
          ),
        ],
      );

      try {
        await tester.pumpWidget(MaterialApp.router(routerConfig: testRouter));

        await tester.pumpAndSettle();

        testRouter.go('/dashboard/details');

        await tester.pumpAndSettle();

        expect(find.text('Dashboard Details'), findsOneWidget);

        // Switch to another branch.
        await tapDestination(tester, 'nav_calendar');

        expect(currentPath(testRouter), '/calendar');

        // Return to the dashboard branch.
        await tapDestination(tester, 'nav_dashboard');

        expect(currentPath(testRouter), '/dashboard/details');

        expect(find.text('Dashboard Details'), findsOneWidget);

        // Reselect the current branch.
        await tapDestination(tester, 'nav_dashboard');

        expect(currentPath(testRouter), '/dashboard');

        expect(find.text('Dashboard Root'), findsOneWidget);
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());

        testRouter.dispose();
      }
    });
  });
}
