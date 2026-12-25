import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendflow/app/app.dart';
import 'package:spendflow/app/router/app_routes.dart';
import 'package:spendflow/app/router/router_provider.dart';
import 'package:spendflow/core/clock/clock_provider.dart';
import 'package:spendflow/core/database/app_database.dart';
import 'package:spendflow/core/database/database_provider.dart';
import 'package:spendflow/shared/widgets/flow_ui.dart';

import 'helpers/fake_app_clock.dart';

void main() {
  for (final size in [
    const Size(320, 568),
    const Size(800, 1000),
    const Size(800, 360),
  ]) {
    testWidgets('Responsive finance screens and actions at $size', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      tester.platformDispatcher.textScaleFactorTestValue = size.width == 320
          ? 1.5
          : 1;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final id = await db
          .into(db.monthlyPlans)
          .insert(
            MonthlyPlansCompanion.insert(
              year: 2024,
              month: 2,
              familyMode: const Value('transfer'),
            ),
          );
      await db
          .into(db.expenseRecords)
          .insert(
            ExpenseRecordsCompanion.insert(
              monthlyPlanId: id,
              date: '2024-02-10',
              name: 'ค่าเดินทาง',
              category: 'เดินทาง',
              actualSatang: 30000,
              payer: 'family',
            ),
          );
      final income = await db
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
      final container = ProviderContainer(
        overrides: [
          databaseProvider.overrideWithValue(db),
          appClockProvider.overrideWithValue(
            FakeAppClock(DateTime(2024, 2, 29)),
          ),
        ],
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const SpendFlowApp(),
        ),
      );
      await tester.pumpAndSettle();
      final router = container.read(routerProvider);
      Future<void> open(String route) async {
        router.go(route);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: route);
      }

      Future<void> tap(Finder f, {double delta = 130}) async {
        if (f.evaluate().isEmpty) {
          await tester.scrollUntilVisible(
            f,
            delta,
            scrollable: find.byType(Scrollable).first,
            maxScrolls: 15,
          );
        }
        await tester.ensureVisible(f);
        await tester.pumpAndSettle();
        await tester.tap(f);
        await tester.pumpAndSettle();
      }

      Future<void> close() async {
        await tap(find.text('ยกเลิก').last);
      }

      for (final route in [
        AppRoutes.expenses,
        AppRoutes.monthlyPlans,
        AppRoutes.createMonthlyPlan,
        AppRoutes.monthlyPlanEditLocation(id),
        AppRoutes.budget,
        AppRoutes.reports,
        AppRoutes.settings,
        AppRoutes.categories,
        '${AppRoutes.dailyExpenses}?day=10',
      ]) {
        await open(route);
      }
      await open(AppRoutes.family);
      expect(find.byType(FlowBanner), findsOneWidget);
      await tap(find.byKey(const Key('record_family_payment')));
      await tester.enterText(find.byType(TextField).first, '301');
      await tester.pumpAndSettle();
      expect(find.text('ยอดชำระเกินยอดค้าง'), findsOneWidget);
      await tap(find.text('ชำระเต็มจำนวน'));
      expect(
        find.descendant(
          of: find.byType(FlowEditor),
          matching: find.text('฿0.00'),
        ),
        findsOneWidget,
      );
      await tap(find.text('บันทึก'));
      expect(
        (await db.select(db.familyPayments).getSingle()).amountSatang,
        30000,
      );
      await open(AppRoutes.income);
      await tap(find.byKey(ValueKey('add_income_receipt_$income')));
      await tester.enterText(find.byKey(const Key('income_amount')), '9500');
      await tester.pumpAndSettle();
      await tap(find.byKey(const Key('save_income')));
      expect(
        (await db.select(db.incomeReceipts).getSingle()).amountSatang,
        950000,
      );
      await tap(find.byKey(const Key('add_income')), delta: -130);
      await close();
      await open(AppRoutes.expensePlans);
      await tap(find.byKey(const Key('add_expense_plan')));
      await close();
      await open(AppRoutes.calendar);
      await tap(find.text('กำหนดประเภทวัน'));
      await tap(find.text('ทั้งสัปดาห์'));
      await tap(find.text('ปิด'));
      await open(AppRoutes.settings);
      await tap(find.text('ประเภทวัน'));
      await tap(find.text('เพิ่มประเภทวัน'));
      await close();
      await open(AppRoutes.backupRestore);
      final reset = find.byKey(const Key('reset_spendflow'));
      await tester.ensureVisible(reset);
      await tester.pumpAndSettle();
      await tester.tap(reset);
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
      expect(
        tester
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'ล้างข้อมูล'),
            )
            .onPressed,
        isNull,
      );
      await tester.tap(find.text('ยกเลิก').last);
      await tester.pumpAndSettle();
      expect((await db.select(db.monthlyPlans).getSingle()).id, id);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    });
  }
}
