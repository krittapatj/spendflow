import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendflow/app/app.dart';
import 'package:spendflow/core/clock/clock_provider.dart';
import 'package:spendflow/core/database/app_database.dart';
import 'package:spendflow/core/database/database_provider.dart';
import 'package:spendflow/features/calendar/data/calendar_repository.dart';
import 'package:spendflow/features/expense/data/expense_plan_repository.dart';
import 'package:spendflow/features/expense/domain/expense_planner.dart';
import 'package:spendflow/shared/domain/value_objects/money.dart';
import 'package:spendflow/shared/domain/value_objects/year_month.dart';

import '../../helpers/fake_app_clock.dart';

void main() {
  testWidgets(
    'dashboard shows free spending from persisted income and expenses',
    (tester) async {
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(database.close);
      final month = YearMonth(year: 2027, month: 2);
      final id = await database
          .into(database.monthlyPlans)
          .insert(
            MonthlyPlansCompanion.insert(year: month.year, month: month.month),
          );
      await database
          .into(database.incomePlans)
          .insert(
            IncomePlansCompanion.insert(
              monthlyPlanId: id,
              title: 'เงินเดือน',
              kind: 'fixed',
              amountSatang: 100000,
              dueDate: const Value('2027-02-28'),
            ),
          );
      final plans = ExpensePlanRepository(
        database,
        CalendarRepository(database),
      );
      await plans.save(
        monthlyPlanId: id,
        name: 'รถโดยสาร',
        category: 'เดินทาง',
        version: ExpensePlanVersion(
          effectiveFrom: month.firstDay,
          rule: ExpenseRule(
            kind: ExpenseKind.oneTime,
            startsOn: month.firstDay,
            endsOn: month.firstDay,
            defaultTerms: (
              amount: Money.fromBaht(300),
              payer: ExpensePayer.self,
            ),
          ),
        ),
      );
      final expense = (await plans.load(month)).entries.single.plan;
      await database
          .into(database.expenseRecords)
          .insert(
            ExpenseRecordsCompanion.insert(
              monthlyPlanId: id,
              expensePlanId: Value(expense.id),
              date: '2027-02-01',
              name: expense.name,
              category: 'เดินทาง',
              actualSatang: 20000,
              payer: 'self',
            ),
          );

      try {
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

        expect(
          tester
              .widget<Text>(find.byKey(const Key('dashboard_free_spending')))
              .data,
          '฿800.00',
        );
        Future<void> tap(Key key) async {
          final finder = find.byKey(key);
          await tester.ensureVisible(finder);
          await tester.pumpAndSettle();
          await tester.tap(finder);
          await tester.pumpAndSettle();
        }

        await tap(const Key('dashboard_record_expense'));
        await tap(const Key('add_unplanned_expense'));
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
          '25',
        );
        await tap(const Key('save_actual_expense'));
        expect(find.byType(AlertDialog), findsNothing);
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<Text>(find.byKey(const Key('dashboard_free_spending')))
              .data,
          '฿775.00',
        );
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
      }
    },
  );
}
