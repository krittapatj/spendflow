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

import 'package:spendflow/features/monthly_plan/presentation/providers/selected_month_provider.dart';
import 'package:spendflow/features/reports/presentation/report_provider.dart';
import 'package:spendflow/shared/domain/value_objects/year_month.dart';

import '../../../helpers/fake_app_clock.dart';

void main() {
  late AppDatabase database;
  late ProviderContainer container;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
    container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(database),
        appClockProvider.overrideWithValue(FakeAppClock(DateTime(2027, 1, 5))),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    await database.close();
  });

  Future<void> pumpApp(WidgetTester tester, Size size) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const SpendFlowApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openMonthlyPlans(WidgetTester tester) async {
    await pumpApp(tester, const Size(390, 900));
    await tapKey(tester, 'open_monthly_plans');
  }

  testWidgets(
    'Copies and edits a draft, then edits and deletes the saved plan',
    (tester) async {
      final previousId = await database
          .into(database.monthlyPlans)
          .insert(
            MonthlyPlansCompanion.insert(
              year: 2026,
              month: 12,
              familyMode: const Value('transfer'),
              familyPayerName: const Value('พี่สาว'),
              notes: const Value('หมายเหตุของเดือนธันวาคม'),
            ),
          );

      try {
        await openMonthlyPlans(tester);
        final month = YearMonth(year: 2027, month: 1);
        final report = reportProvider((
          start: month.firstDay,
          end: month.lastDay,
        ));
        final subscription = container.listen(report, (_, _) {});
        await tester.pumpAndSettle();
        expect(subscription.read().requireValue!.incomeByMonth, isEmpty);
        expect(find.text('ธันวาคม 2569'), findsOneWidget);
        await tapKey(tester, 'create_monthly_plan');

        // Copy is opt-in even when a previous month exists.
        expect(fieldText(tester, 'monthly_plan_payer'), 'แม่');
        expect(find.byTooltip('ยกเลิกการคัดลอกแผนประจำ'), findsNothing);
        await tapKey(tester, 'copy_previous_month');
        expect(find.byTooltip('ยกเลิกการคัดลอกแผนประจำ'), findsOneWidget);
        expect(fieldText(tester, 'monthly_plan_payer'), 'พี่สาว');
        expect(fieldText(tester, 'monthly_plan_notes'), isEmpty);

        await enterField(tester, 'monthly_plan_payer', 'คุณน้า');
        await enterField(tester, 'monthly_plan_notes', 'แผนมกราคม');
        await tapKey(tester, 'save_monthly_plan');

        expect(find.text('มกราคม 2570'), findsOneWidget);
        final target = (await database.select(database.monthlyPlans).get())
            .singleWhere((plan) => plan.id != previousId);
        expect((target.year, target.month), (2027, 1));
        expect(target.familyMode, 'transfer');
        expect(target.familyPayerName, 'คุณน้า');
        expect(target.notes, 'แผนมกราคม');
        expect(
          subscription.read().requireValue!.incomeByMonth.keys,
          contains(month),
        );

        await tapKey(tester, 'edit_monthly_plan_${target.id}');
        expect(fieldText(tester, 'monthly_plan_payer'), 'คุณน้า');
        await enterField(tester, 'monthly_plan_notes', 'ปรับแผนมกราคม');
        await tapKey(tester, 'save_monthly_plan');

        final edited = (await database.select(database.monthlyPlans).get())
            .singleWhere((plan) => plan.id == target.id);
        expect(edited.notes, 'ปรับแผนมกราคม');
        expect((edited.year, edited.month), (2027, 1));

        await tapKey(tester, 'edit_monthly_plan_${target.id}');
        await tapKey(tester, 'delete_monthly_plan_${target.id}');
        final dialog = find.byType(AlertDialog);
        expect(dialog, findsOneWidget);
        final confirm = find.descendant(
          of: dialog,
          matching: find.text('ลบแผน'),
        );
        await tester.tap(confirm);
        await tester.pumpAndSettle();

        expect(find.text('มกราคม 2570'), findsNothing);
        expect(find.text('ธันวาคม 2569'), findsOneWidget);
        final previous = await database
            .select(database.monthlyPlans)
            .getSingle();
        expect(previous.id, previousId);
        expect(subscription.read().requireValue!.incomeByMonth, isEmpty);
        subscription.close();
        expect(previous.familyPayerName, 'พี่สาว');
        expect(previous.notes, 'หมายเหตุของเดือนธันวาคม');
      } finally {
        await unmountApp(tester);
      }
    },
  );

  testWidgets('Reports a missing previous month and blocks a duplicate plan', (
    tester,
  ) async {
    final targetId = await database
        .into(database.monthlyPlans)
        .insert(MonthlyPlansCompanion.insert(year: 2027, month: 1));
    await database
        .into(database.monthlyPlans)
        .insert(
          MonthlyPlansCompanion.insert(
            year: 2026,
            month: 11,
            familyMode: const Value('transfer'),
            familyPayerName: const Value('พี่สาว'),
          ),
        );

    try {
      await openMonthlyPlans(tester);
      await tapKey(tester, 'create_monthly_plan');
      await tapKey(tester, 'copy_previous_month');

      expect(find.text('ไม่พบแผนของเดือนก่อนหน้า'), findsOneWidget);
      expect(fieldText(tester, 'monthly_plan_payer'), 'แม่');

      await enterField(tester, 'monthly_plan_payer', 'คุณน้า');
      await tapKey(tester, 'save_monthly_plan');
      expect(find.text('มีแผนรายเดือนนี้แล้ว'), findsOneWidget);
      expect(find.text('เปิดแผนเดิม'), findsOneWidget);

      final plans = await database.select(database.monthlyPlans).get();
      expect(plans, hasLength(2));
      expect(
        plans.singleWhere((plan) => plan.id == targetId).familyPayerName,
        'แม่',
      );

      final openExisting = find.text('เปิดแผนเดิม');
      await tester.ensureVisible(openExisting);
      await tester.tap(openExisting);
      await tester.pumpAndSettle();
      expect(find.text('แก้ไขแผนรายเดือน'), findsOneWidget);
      expect(fieldText(tester, 'monthly_plan_payer'), 'แม่');
    } finally {
      await unmountApp(tester);
    }
  });

  testWidgets(
    'Creates a selected Buddhist month and year on a compact screen',
    (tester) async {
      try {
        await pumpApp(tester, const Size(320, 640));
        container.read(routerProvider).go(AppRoutes.createMonthlyPlan);
        await tester.pumpAndSettle();
        await tapKey(tester, 'monthly_plan_pick_month');

        final dialog = find.byType(AlertDialog);
        final monthPicker = find.descendant(
          of: dialog,
          matching: find.byType(DropdownButtonFormField<int>),
        );
        await tester.tap(monthPicker);
        await tester.pumpAndSettle();
        await tester.tap(find.text('กุมภาพันธ์').last);
        await tester.pumpAndSettle();

        final yearField = find.descendant(
          of: dialog,
          matching: find.byType(TextFormField),
        );
        await tester.enterText(yearField, '2571');
        await tester.tap(find.text('เลือกเดือน'));
        await tester.pumpAndSettle();

        expect(find.text('กุมภาพันธ์ 2571'), findsOneWidget);
        await tapKey(tester, 'save_monthly_plan');

        expect(find.text('แผนรายเดือน'), findsOneWidget);
        expect(find.text('กุมภาพันธ์ 2571'), findsOneWidget);
        final plan = await database.select(database.monthlyPlans).getSingle();
        expect((plan.year, plan.month), (2028, 2));
        expect(container.read(selectedMonthProvider).year, 2028);
        container.read(selectedMonthProvider.notifier).goToCurrentMonth();
        await tapKey(tester, 'open_monthly_plan_${plan.id}');
        expect(find.text('กุมภาพันธ์ 2571'), findsOneWidget);
        expect(
          find.byKey(const Key('dashboard_free_spending')),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      } finally {
        await unmountApp(tester);
      }
    },
  );
}

Future<void> tapKey(WidgetTester tester, String key) async {
  final target = find.byKey(Key(key));
  expect(target, findsOneWidget);
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

String fieldText(WidgetTester tester, String key) {
  final editable = find.descendant(
    of: find.byKey(Key(key)),
    matching: find.byType(EditableText),
  );
  return tester.widget<EditableText>(editable).controller.text;
}

Future<void> enterField(WidgetTester tester, String key, String value) async {
  final field = find.byKey(Key(key));
  await tester.ensureVisible(field);
  await tester.enterText(field, value);
  await tester.pumpAndSettle();
}

Future<void> unmountApp(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpAndSettle();
}
