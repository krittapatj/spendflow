import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:spendflow/app/theme/app_theme.dart';
import 'package:spendflow/shared/widgets/empty_state.dart';
import 'package:spendflow/shared/widgets/loading_indicator.dart';
import 'package:spendflow/shared/widgets/error_state.dart';

void main() {
  Future<void> pumpState(WidgetTester tester, Widget child) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(body: Center(child: child)),
      ),
    );

    await tester.pump();
  }

  group('EmptyState', () {
    testWidgets('Displays title and description', (tester) async {
      await pumpState(
        tester,
        const EmptyState(
          title: 'ยังไม่มีข้อมูล',
          description: 'เพิ่มข้อมูลรายการแรก',
        ),
      );

      expect(find.text('ยังไม่มีข้อมูล'), findsOneWidget);

      expect(find.text('เพิ่มข้อมูลรายการแรก'), findsOneWidget);
    });

    testWidgets('Hides action when callback is not provided', (tester) async {
      await pumpState(
        tester,
        const EmptyState(title: 'ยังไม่มีข้อมูล', actionLabel: 'เพิ่มข้อมูล'),
      );

      expect(find.byKey(const Key('empty_state_action')), findsNothing);
    });

    testWidgets('Calls action callback when pressed', (tester) async {
      var actionCount = 0;

      await pumpState(
        tester,
        EmptyState(
          title: 'ยังไม่มีข้อมูล',
          actionLabel: 'เพิ่มข้อมูล',
          onAction: () {
            actionCount++;
          },
        ),
      );

      await tester.tap(find.byKey(const Key('empty_state_action')));

      await tester.pump();

      expect(actionCount, 1);
    });
  });

  group('LoadingIndicator', () {
    testWidgets('Displays progress indicator and default message', (
      tester,
    ) async {
      await pumpState(tester, const LoadingIndicator());

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      expect(find.text('กำลังโหลดข้อมูล...'), findsOneWidget);
    });

    testWidgets('Displays custom loading message', (tester) async {
      await pumpState(
        tester,
        const LoadingIndicator(message: 'กำลังโหลดแผนรายเดือน...'),
      );

      expect(find.text('กำลังโหลดแผนรายเดือน...'), findsOneWidget);
    });

    testWidgets('Supports loading without a message', (tester) async {
      await pumpState(tester, const LoadingIndicator(message: null));

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      expect(find.byKey(const Key('loading_message')), findsNothing);
    });
  });

  group('ErrorState', () {
    testWidgets('Displays error title and message', (tester) async {
      await pumpState(
        tester,
        const ErrorState(message: 'ไม่สามารถโหลดข้อมูลได้'),
      );

      expect(find.text('เกิดข้อผิดพลาด'), findsOneWidget);

      expect(find.text('ไม่สามารถโหลดข้อมูลได้'), findsOneWidget);
    });

    testWidgets('Hides retry button without callback', (tester) async {
      await pumpState(
        tester,
        const ErrorState(message: 'ไม่สามารถโหลดข้อมูลได้'),
      );

      expect(find.byKey(const Key('error_state_retry')), findsNothing);
    });

    testWidgets('Calls retry callback when pressed', (tester) async {
      var retryCount = 0;

      await pumpState(
        tester,
        ErrorState(
          message: 'ไม่สามารถโหลดข้อมูลได้',
          onRetry: () {
            retryCount++;
          },
        ),
      );

      await tester.tap(find.byKey(const Key('error_state_retry')));

      await tester.pump();

      expect(retryCount, 1);
    });
  });
}
