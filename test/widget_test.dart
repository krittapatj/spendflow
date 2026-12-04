import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:spendflow/app/app.dart';
import 'package:spendflow/app/theme/app_colors.dart';
import 'package:spendflow/app/theme/app_typography.dart';
import 'package:spendflow/app/theme/theme_preview_screen.dart';

void main() {
  testWidgets('SpendFlow application starts successfully', (tester) async {
    await tester.pumpWidget(const SpendFlowApp());
    await tester.pumpAndSettle();

    expect(find.text('SpendFlow'), findsOneWidget);
    expect(find.text('ภาพรวมรายเดือน'), findsOneWidget);
    expect(find.byType(ThemePreviewScreen), findsOneWidget);
  });

  testWidgets('SpendFlow uses Material Design 3', (tester) async {
    await tester.pumpWidget(const SpendFlowApp());
    await tester.pumpAndSettle();

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));

    expect(app.theme?.useMaterial3, isTrue);
    expect(app.themeMode, ThemeMode.light);
    expect(app.theme?.colorScheme.primary, AppColors.primaryDark);
  });

  testWidgets('SpendFlow uses Thai locale and font', (tester) async {
    await tester.pumpWidget(const SpendFlowApp());
    await tester.pumpAndSettle();

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));

    expect(app.locale, const Locale('th', 'TH'));

    expect(
      app.theme?.textTheme.bodyMedium?.fontFamily,
      AppTypography.fontFamily,
    );
  });

  testWidgets('Preview displays calculated free spending', (tester) async {
    await tester.pumpWidget(const SpendFlowApp());
    await tester.pumpAndSettle();

    expect(find.text('฿450.00'), findsOneWidget);
  });

  testWidgets('Preview button displays a snackbar', (tester) async {
    await tester.pumpWidget(const SpendFlowApp());
    await tester.pumpAndSettle();

    final button = find.text('บันทึกค่าใช้จ่าย');

    await tester.scrollUntilVisible(
      button,
      200,
      scrollable: find.byType(Scrollable).first,
    );

    await tester.tap(button);
    await tester.pumpAndSettle();

    expect(find.text('ทดสอบการแสดง SnackBar สำเร็จ'), findsOneWidget);
  });

  testWidgets('Preview opens and closes a dialog', (tester) async {
    await tester.pumpWidget(const SpendFlowApp());
    await tester.pumpAndSettle();

    final button = find.text('ดูรายละเอียด');

    await tester.scrollUntilVisible(
      button,
      200,
      scrollable: find.byType(Scrollable).first,
    );

    await tester.tap(button);
    await tester.pumpAndSettle();

    expect(find.text('ทดสอบ Dialog'), findsOneWidget);

    await tester.tap(find.text('ตกลง'));
    await tester.pumpAndSettle();

    expect(find.text('ทดสอบ Dialog'), findsNothing);
  });
}
