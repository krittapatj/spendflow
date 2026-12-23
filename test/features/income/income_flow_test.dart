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
    'creates a fixed income and records the actual receipt from Dashboard',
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

      await _tap(tester, find.byKey(const Key('open_monthly_income')));
      await _tap(tester, find.byKey(const Key('add_income')));
      await tester.enterText(
        find.byKey(const Key('income_title')),
        'เงินเดือน',
      );
      await tester.enterText(find.byKey(const Key('income_amount')), '1000.25');
      await _tap(tester, find.byKey(const Key('save_income')));

      final plan = await database.select(database.incomePlans).getSingle();
      expect(plan.amountSatang, 100025);
      expect(plan.dueDate, '2027-02-28');
      expect(_total(tester, 'income_forecast'), '฿1,000.25');
      expect(_total(tester, 'income_received'), '฿0.00');

      await _tap(tester, find.text('เงินเดือน'));
      await _tap(tester, find.byKey(ValueKey('add_income_receipt_${plan.id}')));
      await tester.enterText(find.byKey(const Key('income_amount')), '450');
      await _tap(tester, find.byKey(const Key('save_income')));

      final receipt = await database
          .select(database.incomeReceipts)
          .getSingle();
      expect(receipt.receivedDate, '2027-02-12');
      expect(receipt.amountSatang, 45000);
      expect(_total(tester, 'income_received'), '฿450.00');
      expect(_total(tester, 'income_forecast'), '฿1,000.25');
      expect(_total(tester, 'income_accrued'), '฿0.00');
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    },
  );
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

String? _total(WidgetTester tester, String key) =>
    tester.widget<Text>(find.byKey(ValueKey(key))).data;
