import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendflow/app/error_reporting.dart';
import 'package:spendflow/features/expense/data/expense_tracking_repository.dart';
import 'package:spendflow/features/expense/presentation/expense_tracking_lifecycle.dart';
import 'package:spendflow/features/expense/presentation/expense_tracking_providers.dart';

class _FailedSync extends Fake implements ExpenseTrackingRepository {
  @override
  Future<void> synchronize() async {
    throw StateError('SQL parameters include private expense details');
  }
}

void main() {
  test('production diagnostics omit raw exceptions, context and stacks', () {
    final dispatcher = PlatformDispatcher.instance;
    final oldPlatformHandler = dispatcher.onError;
    final oldFlutterHandler = FlutterError.onError;
    final oldPresenter = FlutterError.presentError;
    addTearDown(() {
      dispatcher.onError = oldPlatformHandler;
      FlutterError.onError = oldFlutterHandler;
      FlutterError.presentError = oldPresenter;
    });
    final reports = <FlutterErrorDetails>[];
    FlutterError.presentError = reports.add;
    installPrivateErrorHandlers();

    final error = StateError('SQL parameters include private expense details');
    final stack = StackTrace.fromString('private path');
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stack,
        context: ErrorDescription('private context'),
        library: 'private library',
      ),
    );
    FlutterError.reportError(
      FlutterErrorDetails(exception: error, silent: true),
    );
    expect(dispatcher.onError!(error, stack), isTrue);

    expect(reports.map((report) => report.exception), [
      'SpendFlow framework error.',
      'SpendFlow asynchronous error.',
    ]);
    for (final report in reports) {
      expect(report.stack, StackTrace.empty);
      expect(report.context, isNull);
      expect(report.library, isNot('private library'));
    }
  });

  testWidgets('automatic sync omits SQLite details even in debug builds', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          expenseTrackingRepositoryProvider.overrideWithValue(_FailedSync()),
        ],
        child: const ExpenseTrackingLifecycle(child: SizedBox.shrink()),
      ),
    );
    expect(tester.takeException(), 'Automatic expense synchronization failed.');
  });
}
