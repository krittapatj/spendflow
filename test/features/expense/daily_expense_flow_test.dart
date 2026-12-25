import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendflow/app/app.dart';
import 'package:spendflow/core/clock/clock_provider.dart';
import 'package:spendflow/core/database/app_database.dart';
import 'package:spendflow/core/database/database_provider.dart';
import 'package:spendflow/features/expense/domain/expense_planner.dart';

import '../../helpers/fake_app_clock.dart';

void main() {
  for (final fromCalendar in [true, false]) {
    testWidgets(
      'adds an actual unplanned expense from calendar = $fromCalendar',
      (tester) async {
        final database = AppDatabase.forTesting(NativeDatabase.memory());
        addTearDown(database.close);
        final planId = await database
            .into(database.monthlyPlans)
            .insert(MonthlyPlansCompanion.insert(year: 2027, month: 2));
        await database
            .into(database.familyModeChanges)
            .insert(
              FamilyModeChangesCompanion.insert(
                monthlyPlanId: planId,
                effectiveFrom: '2027-02-10',
                mode: 'self_paid',
              ),
            );
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              databaseProvider.overrideWithValue(database),
              appClockProvider.overrideWithValue(
                FakeAppClock(DateTime(2027, 2, 12)),
              ),
            ],
            child: const SpendFlowApp(),
          ),
        );
        await tester.pumpAndSettle();

        Future<void> tap(Key key) async {
          final control = find.byKey(key);
          await tester.ensureVisible(control);
          await tester.pumpAndSettle();
          await tester.tap(control);
          await tester.pumpAndSettle();
        }

        if (fromCalendar) {
          await tap(const Key('nav_calendar'));
          await tap(const ValueKey('calendar_day_8'));
          await tap(const Key('calendar_expenses'));
        } else {
          await tap(const Key('nav_expenses'));
          await tap(const Key('open_daily_expenses'));
        }
        await tap(const Key('add_unplanned_expense'));
        final dropdown = tester.widget<DropdownButton<ExpensePayer>>(
          find.byType(DropdownButton<ExpensePayer>),
        );
        expect(
          dropdown.items!.map((item) => item.value),
          fromCalendar ? ExpensePayer.values : [ExpensePayer.self],
        );
        expect(dropdown.onChanged == null, !fromCalendar);
        await tester.enterText(
          find.byKey(const Key('actual_expense_name')),
          'ของใช้',
        );
        await tester.enterText(
          find.byKey(const Key('actual_expense_category')),
          'ทั่วไป',
        );
        await tester.enterText(
          find.byKey(const Key('actual_expense_amount')),
          '75.25',
        );
        await tap(const Key('save_actual_expense'));

        final actual = await database
            .select(database.expenseRecords)
            .getSingle();
        expect(
          (actual.name, actual.date, actual.actualSatang),
          ('ของใช้', fromCalendar ? '2027-02-08' : '2027-02-12', 7525),
        );
        expect(find.text('ของใช้'), findsOneWidget);
        expect(find.byTooltip('ลบรายจ่ายนอกแผน'), findsOneWidget);
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
      },
    );
  }
}
