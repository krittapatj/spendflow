import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendflow/features/settings/presentation/widgets/backup_password_dialog.dart';

void main() {
  const password = 'รหัสตัวอย่าง 12345678';
  final first = find.byKey(const Key('backup_password'));
  final repeat = find.byKey(const Key('confirm_backup_password'));
  final next = find.byKey(const Key('continue_backup'));
  String? result;

  Future<void> open(WidgetTester tester, {bool exporting = true}) async {
    result = null;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                result = await showDialog<String>(
                  context: context,
                  builder: (_) => BackupPasswordDialog(exporting: exporting),
                );
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder target) async {
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  for (final size in [const Size(320, 568), const Size(800, 1000)]) {
    testWidgets(
      'password export defaults to protected, validates and confirms at $size',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = size;
        tester.platformDispatcher.textScaleFactorTestValue = size.width == 320
            ? 1.5
            : 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await open(tester);
        expect(
          tester
              .widgetList<TextField>(find.byType(TextField))
              .every(
                (field) =>
                    field.obscureText &&
                    !field.enableSuggestions &&
                    !field.enableIMEPersonalizedLearning,
              ),
          isTrue,
        );
        await tester.enterText(first, 'short');
        await tester.enterText(repeat, 'different');
        await tap(tester, next);
        expect(find.text('ตั้งรหัสผ่านอย่างน้อย 12 ตัวอักษร'), findsOneWidget);
        expect(find.text('รหัสผ่านไม่ตรงกัน'), findsOneWidget);
        expect(result, isNull);
        await tester.enterText(first, password);
        await tester.enterText(repeat, password);
        await tap(tester, next);
        expect(result, password);
      },
    );
  }

  testWidgets(
    'plain export requires a deliberate choice and displays disclosure',
    (tester) async {
      await open(tester);
      await tap(tester, find.byKey(const Key('protect_backup')));
      expect(first, findsNothing);
      expect(find.textContaining('ทุกคนที่มีไฟล์นี้'), findsOneWidget);
      expect(find.text('บันทึกโดยไม่เข้ารหัส'), findsOneWidget);
      await tap(tester, next);
      expect(result, isEmpty);
    },
  );

  testWidgets(
    'restore only offers unlocking, cancellation returns no password',
    (tester) async {
      await open(tester, exporting: false);
      expect(repeat, findsNothing);
      expect(find.byKey(const Key('protect_backup')), findsNothing);
      await tester.enterText(first, password);
      await tap(tester, find.text('ยกเลิก'));
      expect(result, isNull);
      await tap(tester, find.text('open'));
      await tap(tester, next);
      expect(find.text('กรุณาใส่รหัสผ่าน'), findsOneWidget);
      await tester.enterText(first, password);
      await tap(tester, next);
      expect(result, password);
    },
  );
}
