import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendflow/app/app.dart';
import 'package:spendflow/core/clock/clock_provider.dart';
import 'package:spendflow/core/database/app_database.dart';
import 'package:spendflow/core/database/database_provider.dart';

import '../../helpers/fake_app_clock.dart';

void main() {
  testWidgets(
    'a monthly expense plan can be saved and projected from the expenses tab',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 850);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(database.close);
      await database
          .into(database.monthlyPlans)
          .insert(MonthlyPlansCompanion.insert(year: 2027, month: 2));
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

      await tap(const Key('nav_expenses'));
      await tap(const Key('open_expense_plans'));
      await tap(const Key('add_expense_plan'));
      await tester.enterText(
        find.byKey(const Key('expense_plan_name')),
        'อาหารกลางวัน',
      );
      await tester.enterText(
        find.byKey(const Key('expense_plan_category')),
        'อาหาร',
      );
      await tester.enterText(
        find.byKey(const Key('expense_plan_amount')),
        '100.50',
      );
      await tap(const Key('save_expense_plan'));

      expect(find.text('อาหารกลางวัน'), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const Key('expense_plan_total'))).data,
        '฿2,814.00',
      );
      expect(
        (await database.select(database.expensePlanVersions).getSingle())
            .defaultSatang,
        10050,
      );
      expect(
        (await database.select(database.expenseCategories).getSingle()).name,
        'อาหาร',
      );

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    },
  );
}
