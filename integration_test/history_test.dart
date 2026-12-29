import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:spendflow/core/database/app_database.dart';
import 'package:spendflow/features/calendar/data/calendar_repository.dart';
import 'package:spendflow/features/expense/data/expense_plan_repository.dart';
import 'package:spendflow/features/expense/data/expense_tracking_repository.dart';
import 'package:spendflow/features/income/data/income_repository.dart';
import 'package:spendflow/features/reports/data/report_repository.dart';
import 'package:spendflow/features/settings/data/backup_repository.dart';

import '../test/helpers/fake_app_clock.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Sixty months of history survive export and restore', (
    tester,
  ) async {
    final dir = await Directory.systemTemp.createTemp('sf_history_');
    final db = AppDatabase.forTesting(
      NativeDatabase(File('${dir.path}/history.sqlite')),
    );
    try {
      final calendar = CalendarRepository(db);
      final clock = FakeAppClock(DateTime(2029, 12, 31));
      final tracking = ExpenseTrackingRepository(
        db,
        ExpensePlanRepository(db, calendar),
        clock,
      );
      final reports = ReportRepository(
        db,
        tracking,
        IncomeRepository(db, calendar, clock),
      );
      final start = DateTime(2025);
      var count = 0;
      for (var i = 1; i <= 60; i++) {
        final date = DateTime(2025, i);
        final id = await db
            .into(db.monthlyPlans)
            .insert(
              MonthlyPlansCompanion.insert(year: date.year, month: date.month),
            );
        final rows = i * 50000 ~/ 60 - count;
        count += rows;
        await db.customStatement(
          """
 WITH RECURSIVE numbers(n) AS (SELECT 1 UNION ALL SELECT n+1 FROM numbers WHERE n < ?)
 INSERT INTO expense_records(monthly_plan_id,date,name,category,actual_satang,payer)
 SELECT ?,?, 'รายการ ' || n,'ทั่วไป',1025,'self' FROM numbers
 """,
          [rows, id, date.toIso8601String().substring(0, 10)],
        );
        if (![1, 12, 36, 60].contains(i)) continue;
        final watch = Stopwatch()..start();
        final result = await reports.load((
          start: start,
          end: DateTime(2025, i + 1, 0),
        ));
        watch.stop();
        expect(result.lines, hasLength(count));
        expect(result.expenses.recorded.satang, count * 1025);
        expect(result.incomeByMonth, hasLength(i));
        debugPrint(
          'SF8 months=$i rows=$count reportMs=${watch.elapsedMilliseconds} rssMiB=${ProcessInfo.currentRss ~/ 1048576}',
        );
      }
      final sync = Stopwatch()..start();
      await tracking.synchronize();
      sync.stop();
      debugPrint('SF95 rows=$count syncMs=${sync.elapsedMilliseconds}');
      final backup = BackupRepository(db);
      final copy = File('${dir.path}/backup.sqlite');
      final timer = Stopwatch()..start();
      await backup.exportTo(copy);
      final exportMs = timer.elapsedMilliseconds;
      await backup.reset();
      timer.reset();
      await backup.restoreFrom(copy);
      debugPrint(
        'SF8 exportMs=$exportMs restoreMs=${timer.elapsedMilliseconds}',
      );
      final row = await db
          .customSelect(
            'SELECT COUNT(*) AS total, SUM(actual_satang) AS amount FROM expense_records',
          )
          .getSingle();
      expect(row.read<int>('total'), 50000);
      expect(row.read<int>('amount'), 51250000);
    } finally {
      await db.close();
      await dir.delete(recursive: true);
    }
  });
}
