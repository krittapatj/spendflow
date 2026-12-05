import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'package:spendflow/app/router/app_routes.dart';
import 'package:spendflow/app/shell/main_shell_screen.dart';
import 'package:spendflow/app/theme/theme_preview_screen.dart';
import 'package:spendflow/shared/widgets/route_error_screen.dart';
import 'package:spendflow/shared/widgets/route_placeholder_screen.dart';

abstract final class AppRouter {
  static GoRouter create({String initialLocation = AppRoutes.dashboard}) {
    // Root navigator
    final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

    // Independent branch navigators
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

      // Error handling
      errorBuilder: (context, state) {
        return RouteErrorScreen(location: state.uri.path);
      },

      routes: [
        // Root redirect
        GoRoute(
          path: AppRoutes.root,
          redirect: (context, state) {
            return AppRoutes.dashboard;
          },
        ),

        // Main application navigation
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
                    return const ThemePreviewScreen();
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
                    return const RoutePlaceholderScreen(
                      title: 'ปฏิทิน',
                      description: 'จัดการวันทำงาน วันหยุด และประเภทของวัน',
                      icon: Icons.calendar_month_outlined,
                      routePath: AppRoutes.calendar,
                    );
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
                    return const RoutePlaceholderScreen(
                      title: 'รายการ',
                      description:
                          'จัดการแผนค่าใช้จ่ายและบันทึกค่าใช้จ่ายรายวัน',
                      icon: Icons.receipt_long_outlined,
                      routePath: AppRoutes.expenses,
                    );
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
                    return const RoutePlaceholderScreen(
                      title: 'รายงาน',
                      description: 'ดูสรุปรายรับ รายจ่าย เงินออม และงบประมาณ',
                      icon: Icons.bar_chart_rounded,
                      routePath: AppRoutes.reports,
                    );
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
                    return const RoutePlaceholderScreen(
                      title: 'ตั้งค่า',
                      description: 'จัดการการตั้งค่า หมวดหมู่ และข้อมูลของแอป',
                      icon: Icons.settings_outlined,
                      routePath: AppRoutes.settings,
                    );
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
