import 'package:spendflow/features/dashboard/presentation/providers/dashboard_overview_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:spendflow/app/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spendflow/core/clock/clock_provider.dart';
import 'package:spendflow/app/theme/app_colors.dart';
import 'package:spendflow/app/theme/app_typography.dart';
import 'package:spendflow/features/dashboard/presentation/screens/dashboard_screen.dart';

import 'helpers/fake_app_clock.dart';

Future<void> pumpSpendFlow(WidgetTester tester) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        dashboardOverviewProvider.overrideWith((ref, month) async => null),
        appClockProvider.overrideWithValue(FakeAppClock(DateTime(2026, 12, 5))),
      ],
      child: const SpendFlowApp(),
    ),
  );

  await tester.pumpAndSettle();
}

void main() {
  testWidgets('SpendFlow application starts successfully', (tester) async {
    await pumpSpendFlow(tester);

    expect(find.text('SpendFlow'), findsOneWidget);

    expect(find.text('ภาพรวมรายเดือน'), findsOneWidget);

    expect(find.byType(DashboardScreen), findsOneWidget);
  });

  testWidgets('SpendFlow uses Material Design 3', (tester) async {
    await pumpSpendFlow(tester);

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));

    expect(app.theme?.useMaterial3, isTrue);
    expect(app.themeMode, ThemeMode.light);

    expect(app.theme?.colorScheme.primary, AppColors.primaryDark);
  });

  testWidgets('SpendFlow uses Thai locale and font', (tester) async {
    await pumpSpendFlow(tester);

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));

    expect(app.locale, const Locale('th', 'TH'));

    expect(
      app.theme?.textTheme.bodyMedium?.fontFamily,
      AppTypography.fontFamily,
    );
  });

  testWidgets('Dashboard offers entry points and an empty state', (
    tester,
  ) async {
    await pumpSpendFlow(tester);
    expect(find.text('เดือนนี้ยังไม่มีแผนรายเดือน'), findsOneWidget);
    expect(find.byKey(const Key('dashboard_record_expense')), findsOneWidget);
    expect(find.byKey(const Key('open_monthly_income')), findsOneWidget);
  });

  testWidgets('Selected month initializes from injected clock', (tester) async {
    await pumpSpendFlow(tester);

    expect(find.text('ธันวาคม 2569'), findsOneWidget);
  });

  testWidgets('Next month button updates shared state', (tester) async {
    await pumpSpendFlow(tester);

    await tester.tap(find.byKey(const Key('next_month_button')));

    await tester.pumpAndSettle();

    expect(find.text('มกราคม 2570'), findsOneWidget);
  });

  testWidgets('Previous month button updates shared state', (tester) async {
    await pumpSpendFlow(tester);

    await tester.tap(find.byKey(const Key('previous_month_button')));

    await tester.pumpAndSettle();

    expect(find.text('พฤศจิกายน 2569'), findsOneWidget);
  });

  testWidgets('Current month button resets shared state', (tester) async {
    await pumpSpendFlow(tester);

    await tester.tap(find.byKey(const Key('next_month_button')));

    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('current_month_button')));

    await tester.pumpAndSettle();

    expect(find.text('ธันวาคม 2569'), findsOneWidget);
  });
}
