import 'package:spendflow/features/expense/presentation/expense_tracking_providers.dart';
import 'package:spendflow/features/settings/data/settings_repository.dart';
import 'package:spendflow/features/settings/presentation/providers/settings_preferences_provider.dart';
import 'package:spendflow/features/reports/presentation/report_provider.dart';
import 'package:spendflow/features/dashboard/presentation/providers/dashboard_overview_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:spendflow/app/app.dart';
import 'package:spendflow/app/router/app_routes.dart';
import 'package:spendflow/app/router/router_provider.dart';

import 'package:spendflow/core/clock/clock_provider.dart';
import 'package:spendflow/core/utils/date_utils.dart';

import 'package:spendflow/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:spendflow/features/calendar/presentation/screens/calendar_screen.dart';
import 'package:spendflow/features/expense/presentation/screens/expenses_screen.dart';
import 'package:spendflow/features/reports/presentation/screens/reports_screen.dart';
import 'package:spendflow/features/settings/presentation/screens/settings_screen.dart';

import 'package:spendflow/features/monthly_plan/presentation/providers/selected_month_provider.dart';
import 'package:spendflow/shared/domain/value_objects/year_month.dart';
import 'package:spendflow/shared/widgets/month_selector.dart';

import '../helpers/fake_app_clock.dart';

import 'package:spendflow/features/settings/presentation/providers/database_status_provider.dart';

import '../helpers/fake_database_status.dart';

void main() {
  late ProviderContainer container;

  var sundayFirst = false;
  setUp(() {
    sundayFirst = false;
    container = ProviderContainer(
      overrides: [
        appPreferencesProvider.overrideWith(
          (ref) => Stream.value(
            AppPreferences(defaultPayer: "แม่", weekStartsSunday: sundayFirst),
          ),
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

  Future<void> pumpApp(WidgetTester tester, String route) async {
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const SpendFlowApp(),
      ),
    );

    await tester.pumpAndSettle();

    container.read(routerProvider).go(route);

    await tester.pumpAndSettle();
  }

  for (final size in [
    const Size(320, 568),
    const Size(390, 844),
    const Size(800, 1280),
  ]) {
    testWidgets('main routes fit $size with enlarged text', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpApp(tester, AppRoutes.dashboard);
      for (final route in AppRoutes.mainRoutes) {
        container.read(routerProvider).go(route);
        await tester.pumpAndSettle();
      }
    });
  }
  for (final sunday in [true, false]) {
    testWidgets('Weekly report follows Sunday first = $sunday', (tester) async {
      sundayFirst = sunday;
      await pumpApp(tester, AppRoutes.reports);
      await tester.tap(find.text('เดือน').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('สัปดาห์').last);
      await tester.pumpAndSettle();
      final start = DateTime(2026, 11, sunday ? 29 : 30);
      final end = DateTime(2026, 12, sunday ? 5 : 6);
      expect(
        find.text(
          '${AppDateUtils.formatThaiDate(start)} – ${AppDateUtils.formatThaiDate(end)}',
        ),
        findsOneWidget,
      );
    });
  }
  group('Feature Screens', () {
    // Test 1
    testWidgets('Dashboard displays its feature screen', (tester) async {
      await pumpApp(tester, AppRoutes.dashboard);

      expect(find.byType(DashboardScreen), findsOneWidget);

      expect(find.byType(DashboardScreen), findsOneWidget);
    });

    // Test 2
    testWidgets('Calendar shows a Thai date when a day is selected', (
      tester,
    ) async {
      await pumpApp(tester, AppRoutes.calendar);
      expect(find.byType(CalendarScreen), findsOneWidget);
      expect(find.byType(MonthSelector), findsOneWidget);
      expect(find.byKey(const ValueKey('calendar_day_31')), findsOneWidget);
      expect(find.byKey(const ValueKey('calendar_day_32')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('calendar_day_5')));
      await tester.pumpAndSettle();
      expect(find.text('5 ธันวาคม 2569'), findsOneWidget);

      container
          .read(selectedMonthProvider.notifier)
          .selectMonth(YearMonth(year: 2028, month: 2));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('calendar_selected_date')), findsNothing);
      expect(find.byKey(const ValueKey('calendar_day_29')), findsOneWidget);
      expect(find.byKey(const ValueKey('calendar_day_30')), findsNothing);
    });

    // Test 3
    testWidgets('Expenses displays actions without false status messages', (
      tester,
    ) async {
      await pumpApp(tester, AppRoutes.expenses);

      expect(find.byType(ExpensesScreen), findsOneWidget);

      expect(find.byType(MonthSelector), findsOneWidget);

      expect(find.text('ยังไม่มีรายการค่าใช้จ่าย'), findsNothing);
      expect(find.text('อยู่ระหว่างการพัฒนา'), findsNothing);
      expect(find.byKey(const Key('open_daily_expenses')), findsOneWidget);
      expect(find.byKey(const Key('open_expense_plans')), findsOneWidget);
    });

    // Test 4
    testWidgets('Reports displays month selector and empty state', (
      tester,
    ) async {
      await pumpApp(tester, AppRoutes.reports);

      expect(find.byType(ReportsScreen), findsOneWidget);

      expect(find.byType(MonthSelector), findsOneWidget);

      expect(find.text('ยังไม่มีข้อมูลรายงาน'), findsOneWidget);
    });

    // Test 5
    testWidgets('Settings does not display month selector', (tester) async {
      await pumpApp(tester, AppRoutes.settings);

      expect(find.byType(SettingsScreen), findsOneWidget);

      expect(find.byType(MonthSelector), findsNothing);

      expect(find.text('การตั้งค่า SpendFlow'), findsOneWidget);
    });

    // Test 6
    testWidgets('Calendar can update selected month', (tester) async {
      await pumpApp(tester, AppRoutes.calendar);

      await tester.tap(find.byKey(const Key('next_month_button')));

      await tester.pumpAndSettle();

      expect(
        container.read(selectedMonthProvider),
        YearMonth(year: 2027, month: 1),
      );

      expect(find.text('มกราคม 2570'), findsOneWidget);
    });

    // Test 7
    testWidgets('Shares selected month across feature screens', (tester) async {
      await pumpApp(tester, AppRoutes.calendar);

      container.read(selectedMonthProvider.notifier).nextMonth();

      await tester.pumpAndSettle();

      final router = container.read(routerProvider);

      for (final route in [
        AppRoutes.expenses,
        AppRoutes.reports,
        AppRoutes.dashboard,
      ]) {
        router.go(route);

        await tester.pumpAndSettle();

        final monthLabel = tester.widget<Text>(
          find.byKey(const Key('selected_month_label')),
        );

        expect(monthLabel.data, 'มกราคม 2570');
      }
    });

    // Test 8
    testWidgets('Settings preserves the shared selected month', (tester) async {
      await pumpApp(tester, AppRoutes.reports);

      container
          .read(selectedMonthProvider.notifier)
          .selectMonth(YearMonth(year: 2027, month: 3));

      await tester.pumpAndSettle();

      final router = container.read(routerProvider);

      router.go(AppRoutes.settings);

      await tester.pumpAndSettle();

      expect(
        container.read(selectedMonthProvider),
        YearMonth(year: 2027, month: 3),
      );

      router.go(AppRoutes.calendar);

      await tester.pumpAndSettle();

      expect(find.text('มีนาคม 2570'), findsOneWidget);
    });
  });
}
