import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'package:spendflow/app/router/app_routes.dart';
import 'package:spendflow/app/shell/main_shell_screen.dart';

import 'package:spendflow/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:spendflow/features/calendar/presentation/screens/calendar_screen.dart';
import 'package:spendflow/features/expense/presentation/screens/expenses_screen.dart';
import 'package:spendflow/features/reports/presentation/screens/reports_screen.dart';
import 'package:spendflow/features/settings/presentation/screens/settings_screen.dart';

import 'package:spendflow/shared/widgets/route_error_screen.dart';

abstract final class AppRouter {
  static GoRouter create({String initialLocation = AppRoutes.dashboard}) {
    final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

    final dashboardNavigatorKey = GlobalKey<NavigatorState>(
      debugLabel: 'dashboard',
    );

    final calendarNavigatorKey = GlobalKey<NavigatorState>(
      debugLabel: 'calendar',
    );

    final expensesNavigatorKey = GlobalKey<NavigatorState>(
      debugLabel: 'expenses',
    );

    final reportsNavigatorKey = GlobalKey<NavigatorState>(
      debugLabel: 'reports',
    );

    final settingsNavigatorKey = GlobalKey<NavigatorState>(
      debugLabel: 'settings',
    );

    return GoRouter(
      navigatorKey: rootNavigatorKey,
      initialLocation: initialLocation,
      debugLogDiagnostics: false,

      errorBuilder: (context, state) {
        return RouteErrorScreen(location: state.uri.path);
      },

      routes: [
        GoRoute(
          path: AppRoutes.root,
          redirect: (context, state) {
            return AppRoutes.dashboard;
          },
        ),

        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) {
            return MainShellScreen(navigationShell: navigationShell);
          },

          branches: [
            // Branch 0: Dashboard
            StatefulShellBranch(
              navigatorKey: dashboardNavigatorKey,
              routes: [
                GoRoute(
                  path: AppRoutes.dashboard,
                  name: 'dashboard',
                  builder: (context, state) {
                    return const DashboardScreen();
                  },
                ),
              ],
            ),

            // Branch 1: Calendar
            StatefulShellBranch(
              navigatorKey: calendarNavigatorKey,
              routes: [
                GoRoute(
                  path: AppRoutes.calendar,
                  name: 'calendar',
                  builder: (context, state) {
                    return const CalendarScreen();
                  },
                ),
              ],
            ),

            // Branch 2: Expenses
            StatefulShellBranch(
              navigatorKey: expensesNavigatorKey,
              routes: [
                GoRoute(
                  path: AppRoutes.expenses,
                  name: 'expenses',
                  builder: (context, state) {
                    return const ExpensesScreen();
                  },
                ),
              ],
            ),

            // Branch 3: Reports
            StatefulShellBranch(
              navigatorKey: reportsNavigatorKey,
              routes: [
                GoRoute(
                  path: AppRoutes.reports,
                  name: 'reports',
                  builder: (context, state) {
                    return const ReportsScreen();
                  },
                ),
              ],
            ),

            // Branch 4: Settings
            StatefulShellBranch(
              navigatorKey: settingsNavigatorKey,
              routes: [
                GoRoute(
                  path: AppRoutes.settings,
                  name: 'settings',
                  builder: (context, state) {
                    return const SettingsScreen();
                  },
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
