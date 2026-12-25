import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendflow/core/database/app_database.dart';
import 'package:spendflow/core/database/database_provider.dart';
import 'package:spendflow/features/calendar/presentation/screens/calendar_editor.dart';
import 'package:spendflow/shared/domain/value_objects/year_month.dart';

void main() {
  testWidgets('Sets and resets the selected date type', (tester) async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(database.close);
    await database
        .into(database.monthlyPlans)
        .insert(MonthlyPlansCompanion.insert(year: 2027, month: 2));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(database)],
        child: MaterialApp(
          home: Scaffold(
            body: CalendarEditor(
              month: YearMonth(year: 2027, month: 2),
              initialDay: 1,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('ประเภทปัจจุบัน: ทำงานที่สำนักงาน'), findsOneWidget);

    final picker = find.byType(DropdownButton<int>);
    await tester.ensureVisible(picker);
    await tester.tap(picker);
    await tester.pumpAndSettle();
    await tester.tap(find.text('วันลา').last);
    await tester.pumpAndSettle();
    expect(await database.select(database.calendarDays).get(), isEmpty);
    final save = find.widgetWithText(FilledButton, 'บันทึก 1 วัน');
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(find.text('ประเภทปัจจุบัน: วันลา'), findsOneWidget);
    expect(
      (await database.select(database.calendarDays).getSingle()).date,
      '2027-02-01',
    );

    final reset = find.text('คืนค่าตามรูปแบบสัปดาห์');
    await tester.ensureVisible(reset);
    await tester.tap(reset);
    await tester.pumpAndSettle();
    expect(find.text('ประเภทปัจจุบัน: ทำงานที่สำนักงาน'), findsOneWidget);
    expect(await database.select(database.calendarDays).get(), isEmpty);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
