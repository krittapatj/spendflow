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

import '../../helpers/fake_app_clock.dart';

void main() {
  for (final size in [
    const Size(320, 568),
    const Size(800, 1000),
    const Size(800, 360),
  ]) {
    testWidgets('Dashboard and calendar share recorded amounts at $size', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      if (size.width == 320) {
        tester.platformDispatcher.textScaleFactorTestValue = 1.5;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      }
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final today = DateTime(2024, 2, 11);
      final id = await db
          .into(db.monthlyPlans)
          .insert(MonthlyPlansCompanion.insert(year: 2024, month: 2));
      await ExpensePlanRepository(db, CalendarRepository(db)).save(
        monthlyPlanId: id,
        name: 'ค่าอาหาร',
        category: 'อาหาร',
        version: ExpensePlanVersion(
          effectiveFrom: today,
          rule: ExpenseRule(
            kind: ExpenseKind.budget,
            startsOn: today,
            endsOn: today,
            defaultTerms: (
              amount: Money.fromBaht(100),
              payer: ExpensePayer.self,
            ),
          ),
        ),
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            appClockProvider.overrideWithValue(FakeAppClock(today)),
          ],
          child: const SpendFlowApp(),
        ),
      );
      await tester.pumpAndSettle();
      Future<void> tap(Finder f) async {
        await tester.ensureVisible(f);
        await tester.pumpAndSettle();
        await tester.tap(f);
        await tester.pumpAndSettle();
      }

      expect(find.text('รายการวันนี้'), findsOneWidget);
      await tap(find.text('บันทึกยอด'));
      final amount = find.byKey(const Key('actual_expense_amount'));
      await tester.enterText(amount, '75.25');
      await tester.pumpAndSettle();
      expect(find.text('เหลือ ฿24.75'), findsOneWidget);
      await tap(find.byKey(const Key('save_actual_expense')));
      expect(
        (await db.select(db.expenseRecords).getSingle()).actualSatang,
        7525,
      );
      await tap(find.byKey(const Key('nav_calendar')));
      expect(find.text('บันทึกแล้ว'), findsOneWidget);
      await tap(find.text('แก้ไขยอด'));
      await tap(find.text('ไม่ได้ใช้เงิน'));
      await tap(find.byKey(const Key('save_actual_expense')));
      expect((await db.select(db.expenseRecords).getSingle()).actualSatang, 0);
      await tap(find.byKey(const Key('nav_dashboard')));
      expect(
        tester
            .widget<Text>(find.byKey(const Key('dashboard_free_spending')))
            .data,
        '฿0.00',
      );
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    });
  }
}
