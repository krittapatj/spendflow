import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:spendflow/shared/domain/value_objects/year_month.dart';
import 'package:spendflow/shared/widgets/month_selector.dart';

void main() {
  testWidgets('MonthSelector displays month and invokes callbacks', (
    tester,
  ) async {
    var previousPressed = false;
    var nextPressed = false;
    var currentPressed = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MonthSelector(
            selectedMonth: YearMonth.parse('2026-12'),
            onPrevious: () {
              previousPressed = true;
            },
            onNext: () {
              nextPressed = true;
            },
            onCurrentMonth: () {
              currentPressed = true;
            },
          ),
        ),
      ),
    );

    expect(find.text('ธันวาคม 2569'), findsOneWidget);

    await tester.tap(find.byKey(const Key('previous_month_button')));

    expect(previousPressed, isTrue);

    await tester.tap(find.byKey(const Key('next_month_button')));

    expect(nextPressed, isTrue);

    await tester.tap(find.byKey(const Key('current_month_button')));

    expect(currentPressed, isTrue);
  });
}
