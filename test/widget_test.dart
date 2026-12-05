import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:spendflow/app/app.dart';
import 'package:spendflow/app/dependencies.dart';
import 'package:spendflow/app/theme/app_colors.dart';
import 'package:spendflow/app/theme/app_typography.dart';
import 'package:spendflow/app/theme/theme_preview_screen.dart';

import 'helpers/fake_app_clock.dart';

Future<void> pumpSpendFlow(WidgetTester tester) async {
  await tester.pumpWidget(
    AppDependencies.createScope(
      clock: FakeAppClock(DateTime(2026, 12, 5)),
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

    expect(find.byType(ThemePreviewScreen), findsOneWidget);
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

  testWidgets('Preview displays calculated free spending', (tester) async {
    await pumpSpendFlow(tester);

    final amount = find.text('฿450.00');

    await tester.scrollUntilVisible(
      amount,
      200,
      scrollable: find.byType(Scrollable).first,
    );

    expect(amount, findsOneWidget);
  });

  testWidgets('Preview button displays a snackbar', (tester) async {
    await pumpSpendFlow(tester);

    final button = find.widgetWithText(FilledButton, 'บันทึกค่าใช้จ่าย');

    final dashboardScrollable = find
        .descendant(
          of: find.byType(ThemePreviewScreen),
          matching: find.byType(Scrollable),
        )
        .first;

    await tester.scrollUntilVisible(
      button,
      200,
      scrollable: dashboardScrollable,
    );

    await tester.ensureVisible(button);
    await tester.pumpAndSettle();

    expect(button.hitTestable(), findsOneWidget);

    await tester.tap(button);
    await tester.pumpAndSettle();

    expect(find.text('ทดสอบการแสดง SnackBar สำเร็จ'), findsOneWidget);
  });

  testWidgets('Preview opens and closes a dialog', (tester) async {
    await pumpSpendFlow(tester);

    final button = find.widgetWithText(OutlinedButton, 'ดูรายละเอียด');

    await tester.scrollUntilVisible(
      button,
      200,
      scrollable: find.byType(Scrollable).first,
    );

    await tester.ensureVisible(button);
    await tester.pumpAndSettle();

    await tester.tap(button);
    await tester.pumpAndSettle();

    expect(find.text('ทดสอบ Dialog'), findsOneWidget);

    await tester.tap(find.text('ตกลง'));
    await tester.pumpAndSettle();

    expect(find.text('ทดสอบ Dialog'), findsNothing);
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
