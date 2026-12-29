import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendflow/features/expense/data/expense_tracking_repository.dart';
import 'package:spendflow/features/expense/domain/expense_planner.dart';
import 'package:spendflow/features/reports/presentation/widgets/report_category.dart';

void main() {
  testWidgets('large categories show only one page and reset on collapse', (
    tester,
  ) async {
    final lines = List<ExpenseLine>.generate(
      21,
      (i) => (
        planId: null,
        date: DateTime(2026, 1, 1),
        name: 'Row ${i + 1}',
        category: 'Food',
        payer: ExpensePayer.self,
        planned: null,
        actual: null,
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(child: ReportCategory('Food', lines)),
        ),
      ),
    );
    expect(find.textContaining('Row '), findsNothing);
    await tester.tap(find.text('Food'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Row '), findsNWidgets(20));
    await tester.tap(find.byTooltip('รายการถัดไป'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Row 21'), findsOneWidget);
    expect(find.textContaining('Row '), findsOneWidget);
    await tester.tap(find.text('Food'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Food'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Row '), findsNWidgets(20));
  });
}
