import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:spendflow/features/settings/presentation/widgets/app_info_panel.dart';

void main() {
  Future<void> render(
    WidgetTester tester,
    double width,
    PackageInfo? info,
  ) async {
    await tester.binding.setSurfaceSize(Size(width, 680));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [packageInfoProvider.overrideWith((ref) async => info)],
        child: const MaterialApp(
          home: Scaffold(
            body: MediaQuery(
              data: MediaQueryData(textScaler: TextScaler.linear(1.5)),
              child: SingleChildScrollView(child: AppInfoPanel()),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final width in [320.0, 800.0]) {
    testWidgets(
      'About displays installed version and opens licenses at $width',
      (tester) async {
        await render(
          tester,
          width,
          PackageInfo(
            appName: 'SpendFlow',
            packageName: 'dev.krittapat.spendflow',
            version: '2.10.9',
            buildNumber: '405',
          ),
        );
        expect(find.text('เวอร์ชัน 2.10.9 (Build 405)'), findsOneWidget);
        expect(find.textContaining('ออฟไลน์'), findsOneWidget);
        expect(tester.takeException(), isNull);
        final link = find.text('สิทธิ์การใช้งาน');
        await tester.ensureVisible(link);
        await tester.tap(link);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        expect(find.byType(LicensePage), findsOneWidget);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }

  testWidgets('About keeps licenses available when metadata is missing', (
    tester,
  ) async {
    await render(tester, 320, null);
    expect(find.text('อ่านเวอร์ชันไม่ได้'), findsOneWidget);
    expect(find.text('สิทธิ์การใช้งาน'), findsOneWidget);
  });
}
