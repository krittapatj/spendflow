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
  testWidgets('February UAT shows recorded and reserved amounts separately', (
    tester,
  ) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final month = YearMonth(year: 2024, month: 2);
    final id = await db
        .into(db.monthlyPlans)
        .insert(
          MonthlyPlansCompanion.insert(year: month.year, month: month.month),
        );
    await db
        .into(db.incomePlans)
        .insert(
          IncomePlansCompanion.insert(
            monthlyPlanId: id,
            title: 'เงินเดือน',
            kind: 'fixed',
            amountSatang: 1000000,
            dueDate: const Value('2024-02-29'),
          ),
        );
    final plans = ExpensePlanRepository(db, CalendarRepository(db));
    await plans.save(
      monthlyPlanId: id,
      name: 'อาหาร',
      category: 'อาหาร',
      version: ExpensePlanVersion(
        effectiveFrom: month.firstDay,
        rule: ExpenseRule(
          kind: ExpenseKind.budget,
          startsOn: month.firstDay,
          endsOn: month.lastDay,
          defaultTerms: (amount: Money.fromBaht(100), payer: ExpensePayer.self),
        ),
      ),
    );
    final plan = (await plans.load(month)).entries.single.plan;
    for (final (date, amount, planned) in [
      ('2024-02-08', 7525, true),
      ('2024-02-09', 0, true),
      ('2024-02-10', 12000, true),
      ('2024-02-10', 3000, false),
    ]) {
      await db
          .into(db.expenseRecords)
          .insert(
            ExpenseRecordsCompanion.insert(
              monthlyPlanId: id,
              expensePlanId: Value(planned ? plan.id : null),
              date: date,
              name: planned ? plan.name : 'ขนม',
              category: 'อาหาร',
              actualSatang: amount,
              payer: 'self',
            ),
          );
    }
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          appClockProvider.overrideWithValue(FakeAppClock(month.lastDay)),
        ],
        child: const SpendFlowApp(),
      ),
    );
    await tester.pumpAndSettle();
    final actualRow = find
        .ancestor(of: find.text('รายจ่ายจริง'), matching: find.byType(Wrap))
        .first;
    expect(
      find.descendant(of: actualRow, matching: find.text('฿225.25')),
      findsOneWidget,
    );
    final summary = find
        .ancestor(of: actualRow, matching: find.byType(Column))
        .first;
    final reserved = find.descendant(
      of: summary,
      matching: find.text('กันไว้ ยังไม่ได้จ่าย'),
    );
    final reservedRow = find
        .ancestor(of: reserved, matching: find.byType(Wrap))
        .first;
    expect(
      find.descendant(of: reservedRow, matching: find.text('฿2,600.00')),
      findsOneWidget,
    );
    expect(find.text('฿7,174.75'), findsOneWidget);
    expect(find.text('฿2,825.25'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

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
        expect(find.byKey(const Key('actual_expense_name')), findsOneWidget);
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
