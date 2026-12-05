import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:spendflow/app/router/app_routes.dart';
import 'package:spendflow/features/monthly_plan/presentation/providers/selected_month_provider.dart';
import 'package:spendflow/shared/domain/value_objects/year_month.dart';

import '../../helpers/foundation_test_app.dart';

void main() {
  group('Navigation Regression', () {
    // Test 1
    testWidgets('Visits all five navigation branches', (tester) async {
      final app = FoundationTestApp();

      try {
        await app.pump(tester);

        const destinations = <String, String>{
          'nav_dashboard': AppRoutes.dashboard,
          'nav_calendar': AppRoutes.calendar,
          'nav_expenses': AppRoutes.expenses,
          'nav_reports': AppRoutes.reports,
          'nav_settings': AppRoutes.settings,
        };

        for (final entry in destinations.entries) {
          await app.tapDestination(tester, entry.key);

          expect(app.currentPath, entry.value);

          expect(
            find.byKey(const Key('app_bottom_navigation')),
            findsOneWidget,
          );

          expect(tester.takeException(), isNull);
        }
      } finally {
        await app.dispose(tester);
      }
    });

    // Test 2
    testWidgets('Preserves selected month across all branches', (tester) async {
      final app = FoundationTestApp();

      try {
        await app.pump(tester);

        final selectedMonth = YearMonth(year: 2027, month: 1);

        app.container
            .read(selectedMonthProvider.notifier)
            .selectMonth(selectedMonth);

        await tester.pumpAndSettle();

        const destinations = [
          'nav_calendar',
          'nav_expenses',
          'nav_reports',
          'nav_settings',
          'nav_dashboard',
        ];

        for (final key in destinations) {
          await app.tapDestination(tester, key);

          expect(app.container.read(selectedMonthProvider), selectedMonth);
        }
      } finally {
        await app.dispose(tester);
      }
    });

    // Test 3
    testWidgets('Synchronizes navigation index with router', (tester) async {
      final app = FoundationTestApp();

      try {
        await app.pump(tester);

        const routes = [
          AppRoutes.dashboard,
          AppRoutes.calendar,
          AppRoutes.expenses,
          AppRoutes.reports,
          AppRoutes.settings,
        ];

        for (var index = 0; index < routes.length; index++) {
          await app.navigate(tester, routes[index]);

          final navigationBar = tester.widget<NavigationBar>(
            find.byKey(const Key('app_bottom_navigation')),
          );

          expect(navigationBar.selectedIndex, index);

          expect(app.currentPath, routes[index]);
        }
      } finally {
        await app.dispose(tester);
      }
    });

    // Test 4
    testWidgets('Recovers from an invalid route', (tester) async {
      final app = FoundationTestApp();

      try {
        await app.pump(tester);

        await app.navigate(tester, '/invalid-foundation-route');

        expect(find.byKey(const Key('route_error_title')), findsOneWidget);

        expect(find.byKey(const Key('app_bottom_navigation')), findsNothing);

        final homeButton = find.byKey(const Key('route_error_home_button'));

        await tester.ensureVisible(homeButton);
        await tester.pumpAndSettle();

        await tester.tap(homeButton);
        await tester.pumpAndSettle();

        expect(app.currentPath, AppRoutes.dashboard);

        expect(find.byKey(const Key('app_bottom_navigation')), findsOneWidget);
      } finally {
        await app.dispose(tester);
      }
    });

    // Test 5
    testWidgets('Handles repeated navigation without errors', (tester) async {
      final app = FoundationTestApp();

      try {
        await app.pump(tester);

        final originalRouter = app.router;

        for (var index = 0; index < 3; index++) {
          await app.tapDestination(tester, 'nav_settings');

          await app.tapDestination(tester, 'nav_settings');

          await app.tapDestination(tester, 'nav_calendar');

          await app.tapDestination(tester, 'nav_dashboard');
        }

        expect(app.currentPath, AppRoutes.dashboard);

        expect(identical(originalRouter, app.router), isTrue);

        expect(tester.takeException(), isNull);
      } finally {
        await app.dispose(tester);
      }
    });
  });
}
