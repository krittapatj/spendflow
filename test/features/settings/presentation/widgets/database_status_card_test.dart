import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:spendflow/app/theme/app_theme.dart';
import 'package:spendflow/features/settings/presentation/providers/database_status_provider.dart';
import 'package:spendflow/features/settings/presentation/widgets/database_status_card.dart';
import 'package:spendflow/shared/widgets/loading_indicator.dart';
import 'package:spendflow/shared/widgets/error_state.dart';

import '../../../../helpers/fake_database_status.dart';

void main() {
  Widget createApp({required Future<DatabaseStatus> Function() load}) {
    return ProviderScope(
      overrides: [databaseStatusProvider.overrideWith((ref) => load())],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        home: const Scaffold(
          body: SingleChildScrollView(child: DatabaseStatusCard()),
        ),
      ),
    );
  }

  group('DatabaseStatusCard', () {
    // Test 1
    testWidgets('Displays healthy database status', (tester) async {
      await tester.pumpWidget(createApp(load: () async => fakeDatabaseStatus));

      await tester.pumpAndSettle();

      expect(find.text('พร้อมใช้งาน'), findsOneWidget);
      expect(find.text('Enabled'), findsOneWidget);
      expect(find.text('Schema Version'), findsOneWidget);
      expect(find.text('3 รายการ'), findsOneWidget);
      expect(find.text('5 รายการ'), findsOneWidget);
      expect(find.text('0 รายการ'), findsOneWidget);
    });

    // Test 2
    testWidgets('Displays loading indicator', (tester) async {
      final completer = Completer<DatabaseStatus>();

      await tester.pumpWidget(createApp(load: () => completer.future));

      await tester.pump();

      expect(find.byType(LoadingIndicator), findsOneWidget);

      completer.complete(fakeDatabaseStatus);

      await tester.pumpAndSettle();

      expect(find.byType(LoadingIndicator), findsNothing);
    });

    // Test 3
    testWidgets('Displays error state when loading fails', (tester) async {
      await tester.pumpWidget(
        createApp(
          load: () async {
            throw StateError('Database unavailable');
          },
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(ErrorState), findsOneWidget);

      expect(find.text('ไม่สามารถเปิดฐานข้อมูลได้'), findsOneWidget);
    });

    // Test 4
    testWidgets('Refreshes database status when pressed', (tester) async {
      var loadCount = 0;

      await tester.pumpWidget(
        createApp(
          load: () async {
            loadCount++;
            return fakeDatabaseStatus;
          },
        ),
      );

      await tester.pumpAndSettle();

      expect(loadCount, 1);

      await tester.tap(find.byKey(const Key('database_refresh_button')));

      await tester.pumpAndSettle();

      expect(loadCount, 2);
    });
  });
}
