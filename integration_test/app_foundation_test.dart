import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/services.dart' show MethodChannel, PlatformException;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';

import 'package:spendflow/app/app.dart';
import 'package:spendflow/app/launch_splash.dart';
import 'package:spendflow/app/router/app_routes.dart';
import 'package:spendflow/app/router/router_provider.dart';
import 'package:spendflow/core/clock/clock_provider.dart';
import 'package:spendflow/core/constants/database_constants.dart';
import 'package:spendflow/core/database/app_database.dart';
import 'package:spendflow/core/database/database_provider.dart';
import 'package:spendflow/core/errors/app_exception.dart';
import 'package:spendflow/features/calendar/data/calendar_repository.dart';
import 'package:spendflow/features/expense/data/expense_plan_repository.dart';
import 'package:spendflow/features/expense/data/expense_tracking_repository.dart';
import 'package:spendflow/features/expense/domain/expense_planner.dart';
import 'package:spendflow/features/income/data/income_repository.dart';
import 'package:spendflow/features/reports/data/report_repository.dart';
import 'package:spendflow/features/monthly_plan/presentation/providers/selected_month_provider.dart';
import 'package:spendflow/features/settings/presentation/providers/database_status_provider.dart';
import 'package:spendflow/features/settings/presentation/widgets/backup_password_dialog.dart';
import 'package:spendflow/features/settings/data/backup_repository.dart';
import 'package:spendflow/features/settings/data/backup_protection.dart';
import 'package:spendflow/shared/domain/value_objects/money.dart';
import 'package:spendflow/shared/domain/value_objects/year_month.dart';

import '../test/helpers/fake_app_clock.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'A54 February UAT separates recorded and reserved after SQLite reopen',
    (tester) async {
      final dir = await (await getTemporaryDirectory()).createTemp('sf91_');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/feb.sqlite');
      final month = YearMonth(year: 2024, month: 2);
      final clock = FakeAppClock(month.lastDay);
      final db = AppDatabase.forTesting(NativeDatabase(file));
      try {
        final calendar = CalendarRepository(db);
        final plans = ExpensePlanRepository(db, calendar);
        final tracking = ExpenseTrackingRepository(db, plans, clock);
        final id = await db
            .into(db.monthlyPlans)
            .insert(
              MonthlyPlansCompanion.insert(
                year: 2024,
                month: 2,
                familyMode: const Value('self_paid'),
              ),
            );
        final salary = await db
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
        await IncomeRepository(db, calendar, clock).saveReceipt(
          planId: salary,
          amount: Money.fromBaht(9500),
          date: month.lastDay,
        );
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
              defaultTerms: (
                amount: Money.fromBaht(100),
                payer: ExpensePayer.self,
              ),
            ),
          ),
        );
        final plan = (await plans.load(month)).entries.single.plan;
        for (final (day, satang, planned) in [
          (8, 7525, true),
          (9, 0, true),
          (10, 12000, true),
          (10, 3000, false),
        ]) {
          await tracking.save(
            date: DateTime(2024, 2, day),
            amount: Money.fromSatang(satang),
            name: planned ? 'อาหาร' : 'ขนม',
            category: 'อาหาร',
            payer: ExpensePayer.self,
            notes: '',
            planId: planned ? plan.id : null,
          );
        }
      } finally {
        await db.close();
      }
      final reopened = AppDatabase.forTesting(NativeDatabase(file));
      addTearDown(reopened.close);
      final calendar = CalendarRepository(reopened);
      final tracking = ExpenseTrackingRepository(
        reopened,
        ExpensePlanRepository(reopened, calendar),
        clock,
      );
      await tracking.synchronize();
      await tracking.synchronize();
      final reports = ReportRepository(
        reopened,
        tracking,
        IncomeRepository(reopened, calendar, clock),
      );
      final report = await reports.load((
        start: month.firstDay,
        end: month.lastDay,
      ));
      final totals = report.expenses;
      expect(
        (totals.planned.satang, totals.recorded.satang, totals.reserved.satang),
        (290000, 22525, 260000),
      );
      expect((totals.saved.satang, totals.overspent.satang), (12475, 2000));
      final income = report.incomeByMonth[month]!;
      expect(
        (income.forecast.satang, income.accrued.satang, income.received.satang),
        (1000000, 1000000, 950000),
      );
      expect(totals.freeSpending(income.forecast).satang, 717475);
      final period = (await reports.load((
        start: DateTime(2024, 2, 8),
        end: DateTime(2024, 2, 10),
      ))).expenses;
      expect(
        (period.planned.satang, period.recorded.satang, period.reserved.satang),
        (30000, 22525, 0),
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(reopened),
            appClockProvider.overrideWithValue(clock),
          ],
          child: const SpendFlowApp(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('฿225.25'), findsWidgets);
      expect(find.text('฿2,600.00'), findsWidgets);
      expect(find.text('฿7,174.75'), findsOneWidget);
      expect(find.text('฿2,825.25'), findsNothing);
      expect(
        await reopened.select(reopened.expenseRecords).get(),
        hasLength(4),
      );
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'Dashboard, expense planning and reports agree after recording a payment',
    (tester) async {
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      try {
        final id = await database
            .into(database.monthlyPlans)
            .insert(MonthlyPlansCompanion.insert(year: 2027, month: 2));
        await database
            .into(database.incomePlans)
            .insert(
              IncomePlansCompanion.insert(
                monthlyPlanId: id,
                title: 'เงินเดือน',
                kind: 'fixed',
                amountSatang: 100000,
              ).copyWith(dueDate: const Value('2027-02-28')),
            );
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              databaseProvider.overrideWithValue(database),
              appClockProvider.overrideWithValue(
                FakeAppClock(DateTime(2027, 2, 12)),
              ),
            ],
            child: const LaunchSplash(child: SpendFlowApp()),
          ),
        );
        final icon = find.image(
          const AssetImage('assets/icons/morning_river.png'),
        );
        expect(icon, findsOneWidget);
        await tester.pumpAndSettle();
        expect(icon, findsNothing);

        Future<void> tap(Finder finder) async {
          await tester.ensureVisible(finder);
          await tester.pumpAndSettle();
          await tester.tap(finder);
          await tester.pumpAndSettle();
        }

        Future<void> enter(String key, String value) async {
          final finder = find.byKey(Key(key));
          await tester.ensureVisible(finder);
          await tester.enterText(finder, value);
        }

        String? freeSpending() => tester
            .widget<Text>(find.byKey(const Key('dashboard_free_spending')))
            .data;

        expect(freeSpending(), '฿1,000.00');
        await tap(find.text('แผนรายจ่าย'));
        await tap(find.byKey(const Key('add_expense_plan')));
        await enter('expense_plan_name', 'รถโดยสาร');
        await enter('expense_plan_category', 'เดินทาง');
        await enter('expense_plan_amount', '10.50');
        await tap(find.byKey(const Key('save_expense_plan')));
        expect(find.byType(AlertDialog), findsNothing);

        await tap(find.byType(BackButton));
        expect(freeSpending(), '฿706.00');
        await tap(find.byKey(const Key('dashboard_record_expense')));
        await tap(find.text('นอกแผน'));
        await enter('actual_expense_name', 'ของใช้');
        await enter('actual_expense_category', 'ทั่วไป');
        await enter('actual_expense_amount', '25');
        await tap(find.byKey(const Key('save_actual_expense')));
        expect(find.byType(AlertDialog), findsNothing);

        expect(freeSpending(), '฿681.00');
        await tap(find.byKey(const Key('nav_reports')));
        expect(find.text('รายจ่ายตามแผน · ฿294.00'), findsOneWidget);
        expect(find.text('รายจ่ายจริง · ฿25.00'), findsOneWidget);
        expect(
          (await database.select(database.expenseRecords).getSingle())
              .actualSatang,
          2500,
        );
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
        await database.close();
      }
    },
  );

  // Opt in when an operator can use Android DocumentsUI during the run.
  if (const bool.fromEnvironment('TEST_DOCUMENT_PICKER')) {
    testWidgets('Android document picker cancel, export, import and restore', (
      tester,
    ) async {
      const files = MethodChannel('spendflow/backup_files');
      final cache = await getTemporaryDirectory();
      final dir = await cache.createTemp('spendflow_export_');
      final incoming = await cache.createTemp('spendflow_import_');
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      try {
        final backup = BackupRepository(db);
        final file = File('${dir.path}/backup.sqlite');
        final restored = File('${incoming.path}/restore.sqlite');
        final name =
            'SF8-${DateTime.now().millisecondsSinceEpoch}.spendflow-backup';
        await db.appSettingsDao.setValue('probe', name);
        await backup.exportTo(file);
        final input = {'path': restored.path};
        debugPrint('Cancel the first import');
        expect(await files.invokeMethod<bool>('import', input), isFalse);
        expect(await restored.exists(), isFalse);
        debugPrint('Save $name in Downloads');
        expect(
          await files.invokeMethod<bool>('export', {
            'path': file.path,
            'name': name,
          }),
          isTrue,
        );
        await db.appSettingsDao.setValue('probe', 'changed');
        debugPrint('Select $name');
        expect(await files.invokeMethod<bool>('import', input), isTrue);
        await backup.restoreFrom(restored);
        expect(await db.appSettingsDao.getValue('probe'), name);
      } finally {
        await db.close();
        await dir.delete(recursive: true);
        await incoming.delete(recursive: true);
      }
    });
  }

  testWidgets(
    'Android rejects unsafe backup targets before opening the picker',
    (tester) async {
      const channel = MethodChannel('spendflow/backup_files');
      final cache = await getTemporaryDirectory();
      final incoming = await cache.createTemp('spendflow_import_');
      final outgoing = await cache.createTemp('spendflow_export_');
      try {
        final existing = File('${incoming.path}/restore.sqlite');
        await existing.writeAsString('preserve');
        final oversized = File('${outgoing.path}/backup.sqlite');
        final handle = await oversized.open(mode: FileMode.write);
        try {
          await handle.truncate(256 * 1024 * 1024 + 1);
        } finally {
          await handle.close();
        }
        for (final (method, path, code) in [
          ('import', existing.path, 'FILE_OPEN'),
          ('import', '${incoming.path}/../restore.sqlite', 'FILE_OPEN'),
          ('export', oversized.path, 'FILE_TOO_LARGE'),
        ]) {
          await expectLater(
            channel.invokeMethod<bool>(method, {'path': path}),
            throwsA(
              isA<PlatformException>().having((e) => e.code, 'code', code),
            ),
          );
        }
        expect(await existing.readAsString(), 'preserve');
      } finally {
        await incoming.delete(recursive: true);
        await outgoing.delete(recursive: true);
      }
    },
  );

  testWidgets(
    'Encrypted Android backup requires the correct password before restore',
    (tester) async {
      const password = 'รหัสทดสอบ 12345678';
      final cache = await getTemporaryDirectory();
      final work = await cache.createTemp('sf_protected_');
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      final repository = BackupRepository(db);
      try {
        final source = File('${work.path}/snapshot.sqlite');
        final protected = File('${work.path}/export.spendflow-backup');
        final restored = File('${work.path}/restored.sqlite');
        await db.appSettingsDao.setValue('probe', 'saved');
        await repository.exportTo(source);
        await BackupProtection.encrypt(source, protected, password);
        expect(await BackupProtection.isEncrypted(protected), isTrue);
        await db.appSettingsDao.setValue('probe', 'current');
        await expectLater(
          BackupProtection.decrypt(protected, restored, 'wrong'),
          throwsA(isA<AppException>()),
        );
        expect(await restored.exists(), isFalse);
        expect(await db.appSettingsDao.getValue('probe'), 'current');
        await BackupProtection.decrypt(protected, restored, password);
        await repository.restoreFrom(restored);
        expect(await db.appSettingsDao.getValue('probe'), 'saved');
      } finally {
        await db.close();
        await work.delete(recursive: true);
      }
    },
  );

  testWidgets('SQLite backup restores a validated snapshot on Android', (
    tester,
  ) async {
    final cache = await getTemporaryDirectory();
    final directory = await cache.createTemp('spendflow_backup_integration_');
    final path = File('${directory.path}${Platform.pathSeparator}live.sqlite');
    final snapshot = File(
      '${directory.path}${Platform.pathSeparator}backup.sqlite',
    );
    final database = AppDatabase.forTesting(NativeDatabase(path));
    final repository = BackupRepository(database);
    try {
      await database.appSettingsDao.setValue('backup_probe', 'before');
      await repository.exportTo(snapshot);
      await database.appSettingsDao.setValue('backup_probe', 'after');
      expect(await repository.inspect(snapshot), database.schemaVersion);
      await repository.restoreFrom(snapshot);
      expect(await database.appSettingsDao.getValue('backup_probe'), 'before');
    } finally {
      await database.close();
      await directory.delete(recursive: true);
    }
  });

  Future<void> pumpUntil(WidgetTester tester, bool Function() condition) async {
    const interval = Duration(milliseconds: 100);

    for (var attempt = 0; attempt < 150; attempt++) {
      await tester.pump(interval);

      if (condition()) {
        return;
      }
    }

    fail('Timed out waiting for application state.');
  }

  group('SpendFlow Foundation Integration', () {
    testWidgets(
      'Backup screen protects exports and waits for restore consent',
      (tester) async {
        const channel = MethodChannel('spendflow/backup_files');
        const password = 'SpendFlow test 1234';
        final db = AppDatabase.forTesting(NativeDatabase.memory());
        final container = ProviderContainer(
          overrides: [databaseProvider.overrideWithValue(db)],
        );
        final messenger = tester.binding.defaultBinaryMessenger;
        final workspaces = <Directory>[];
        List<int> bytes = [];
        bool encrypted = false;
        int exportFiles = 0;
        messenger.setMockMethodCallHandler(channel, (call) async {
          final file = File(call.arguments['path'] as String);
          workspaces.add(file.parent);
          if (call.method == 'export') {
            encrypted = await BackupProtection.isEncrypted(file);
            exportFiles = await file.parent.list().length;
            bytes = await file.readAsBytes();
          } else {
            await file.writeAsBytes(bytes);
          }
          return true;
        });
        Future<void> tap(Finder target) async {
          await tester.ensureVisible(target);
          await tester.pump(const Duration(milliseconds: 300));
          await tester.tap(target);
          await tester.pump(const Duration(milliseconds: 400));
        }

        Future<void> unlock({required bool export}) async {
          final button = find.byKey(
            Key(export ? 'export_backup' : 'restore_backup'),
          );
          expect(tester.widget<ListTile>(button).enabled, isTrue);
          await tap(button);
          if (!export) {
            await pumpUntil(tester, () => workspaces.length == 2);
          }
          await pumpUntil(
            tester,
            () => find.byType(BackupPasswordDialog).evaluate().isNotEmpty,
          );
          await tester.enterText(
            find.byKey(const Key('backup_password')),
            password,
          );
          if (export) {
            await tester.enterText(
              find.byKey(const Key('confirm_backup_password')),
              password,
            );
          }
          await tap(find.byKey(const Key('continue_backup')));
        }

        Future<void> waitForIdle() => pumpUntil(
          tester,
          () => find.byType(LinearProgressIndicator).evaluate().isEmpty,
        );
        try {
          await db.appSettingsDao.setValue('probe', 'saved');
          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: container,
              child: const SpendFlowApp(),
            ),
          );
          await tester.pumpAndSettle();
          container.read(routerProvider).go(AppRoutes.backupRestore);
          await tester.pumpAndSettle();
          await unlock(export: true);
          await waitForIdle();
          expect(workspaces, hasLength(1));
          expect(bytes, isNotEmpty);
          expect(encrypted, isTrue);
          expect(exportFiles, 1);
          expect(find.text('สำรองข้อมูลเรียบร้อย'), findsOneWidget);
          await tester.pumpAndSettle();
          await db.appSettingsDao.setValue('probe', 'current');
          await unlock(export: false);
          final consent = find.byType(CheckboxListTile);
          await pumpUntil(tester, () => consent.evaluate().isNotEmpty);
          expect(await db.appSettingsDao.getValue('probe'), 'current');
          final restore = find.widgetWithText(FilledButton, 'กู้คืน');
          expect(tester.widget<FilledButton>(restore).onPressed, isNull);
          await tap(consent);
          await tap(restore);
          await waitForIdle();
          expect(await db.appSettingsDao.getValue('probe'), 'saved');
          expect(workspaces, hasLength(2));
          for (final directory in workspaces) {
            expect(await directory.exists(), isFalse);
          }
        } finally {
          messenger.setMockMethodCallHandler(channel, null);
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pumpAndSettle();
          container.dispose();
          await db.close();
        }
      },
    );

    // Test 1
    testWidgets('Production database opens on Android', (tester) async {
      final database = AppDatabase();

      try {
        expect(await database.isHealthy(), isTrue);

        expect(await database.getDatabaseVersion(), database.schemaVersion);

        expect(await database.isForeignKeysEnabled(), isTrue);
        final location = await database
            .customSelect('PRAGMA database_list')
            .get();
        final main = location.singleWhere(
          (row) => row.read<String>('name') == 'main',
        );
        final documents = await getApplicationDocumentsDirectory();
        // Android can expose one private file through /data/data and /data/user/0.
        expect(
          await FileSystemEntity.identical(
            main.read<String>('file'),
            '${documents.path}/spendflow.sqlite',
          ),
          isTrue,
        );
        expect(
          (await database.customSelect('PRAGMA trusted_schema').getSingle())
              .read<int>('trusted_schema'),
          0,
        );
        expect(
          (await database.customSelect('PRAGMA secure_delete').getSingle())
              .read<int>('secure_delete'),
          1,
        );
      } finally {
        await database.close();
      }
    });

    // Test 2
    testWidgets('Application navigation and real database status', (
      tester,
    ) async {
      final database = AppDatabase.forTesting(NativeDatabase.memory());

      final container = ProviderContainer(
        overrides: [databaseProvider.overrideWithValue(database)],
      );

      try {
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const SpendFlowApp(),
          ),
        );

        await tester.pumpAndSettle();

        final router = container.read(routerProvider);

        expect(
          router.routerDelegate.currentConfiguration.uri.path,
          AppRoutes.dashboard,
        );

        final selectedMonth = YearMonth(year: 2027, month: 1);

        container
            .read(selectedMonthProvider.notifier)
            .selectMonth(selectedMonth);

        await tester.pumpAndSettle();

        const destinations = <String, String>{
          'nav_calendar': AppRoutes.calendar,
          'nav_expenses': AppRoutes.expenses,
          'nav_reports': AppRoutes.reports,
          'nav_settings': AppRoutes.settings,
        };

        for (final entry in destinations.entries) {
          await tester.tap(find.byKey(Key(entry.key)));

          if (entry.value == AppRoutes.settings) {
            await pumpUntil(tester, () {
              final status = container.read(databaseStatusProvider);

              return !status.isLoading;
            });
          }

          await tester.pumpAndSettle();

          expect(
            router.routerDelegate.currentConfiguration.uri.path,
            entry.value,
          );

          expect(container.read(selectedMonthProvider), selectedMonth);
        }

        final status = await container.read(databaseStatusProvider.future);

        expect(status.isHealthy, isTrue);
        expect(status.foreignKeysEnabled, isTrue);
        expect(status.schemaVersion, DatabaseConstants.schemaVersion);
        expect(status.settingsCount, 3);
        expect(status.dayTypesCount, 5);
        expect(status.monthlyPlansCount, 0);

        final readyLabel = find.text('พร้อมใช้งาน');

        final settingsScrollable = find
            .descendant(
              of: find.byType(ListView),
              matching: find.byType(Scrollable),
            )
            .first;

        await tester.scrollUntilVisible(
          readyLabel,
          200,
          scrollable: settingsScrollable,
        );

        await tester.ensureVisible(readyLabel);
        await tester.pumpAndSettle();

        expect(readyLabel, findsOneWidget);

        final package = await PackageInfo.fromPlatform();
        expect(package.packageName, 'dev.krittapat.spendflow');
        expect(package.appName, 'SpendFlow');
        expect(package.version, isNotEmpty);
        expect(int.tryParse(package.buildNumber), isPositive);
        final version = find.byKey(const Key('installed_app_version'));
        await tester.ensureVisible(version);
        await tester.pumpAndSettle();
        expect(
          tester.widget<Text>(version).data,
          'เวอร์ชัน ${package.version} (Build ${package.buildNumber})',
        );

        await tester.tap(find.byKey(const Key('nav_dashboard')));

        await tester.pumpAndSettle();

        expect(
          router.routerDelegate.currentConfiguration.uri.path,
          AppRoutes.dashboard,
        );

        expect(container.read(selectedMonthProvider), selectedMonth);

        expect(tester.takeException(), isNull);
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());

        await tester.pumpAndSettle();

        container.dispose();

        await database.close();
      }
    });

    // Test 3
    testWidgets('SQLite persists data on Android storage', (tester) async {
      final cacheDirectory = await getTemporaryDirectory();

      final directory = await cacheDirectory.createTemp(
        'spendflow_integration_',
      );

      final file = File(
        '${directory.path}'
        '${Platform.pathSeparator}'
        'integration.sqlite',
      );

      AppDatabase? database;

      try {
        database = AppDatabase.forTesting(NativeDatabase(file));

        await database.appSettingsDao.setValue(
          'integration_test',
          'android_persistence',
        );

        await database
            .into(database.monthlyPlans)
            .insert(MonthlyPlansCompanion.insert(year: 2026, month: 12));

        await database.close();
        database = null;

        expect(await file.exists(), isTrue);

        database = AppDatabase.forTesting(NativeDatabase(file));

        expect(
          await database.appSettingsDao.getValue('integration_test'),
          'android_persistence',
        );

        final plans = await database.select(database.monthlyPlans).get();

        expect(plans, hasLength(1));
        expect(plans.single.year, 2026);
        expect(plans.single.month, 12);

        expect(await database.isForeignKeysEnabled(), isTrue);
      } finally {
        try {
          await database?.close();
        } finally {
          if (await directory.exists()) {
            await directory.delete(recursive: true);
          }
        }
      }
    });
  });

  testWidgets('Calendar saves an override to Android SQLite storage', (
    tester,
  ) async {
    final cache = await getTemporaryDirectory();
    final directory = await cache.createTemp('spendflow_calendar_integration_');
    final file = File(
      '${directory.path}${Platform.pathSeparator}calendar.sqlite',
    );
    final database = AppDatabase.forTesting(NativeDatabase(file));
    final container = ProviderContainer(
      overrides: [databaseProvider.overrideWithValue(database)],
    );
    final month = YearMonth(year: 2027, month: 2);

    try {
      try {
        await database
            .into(database.monthlyPlans)
            .insert(
              MonthlyPlansCompanion.insert(
                year: month.year,
                month: month.month,
              ),
            );
        container.read(selectedMonthProvider.notifier).selectMonth(month);
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const SpendFlowApp(),
          ),
        );
        await tester.pumpAndSettle();
        container.read(routerProvider).go(AppRoutes.calendar);
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const ValueKey('calendar_day_1')));
        await tester.pumpAndSettle();
        final editor = find.text('กำหนดประเภทวัน');
        await tester.ensureVisible(editor);
        await tester.tap(editor);
        await tester.pumpAndSettle();
        expect(find.text('ประเภทปัจจุบัน: ทำงานที่สำนักงาน'), findsOneWidget);

        final picker = find.byType(DropdownButton<int>);
        await tester.ensureVisible(picker);
        await tester.tap(picker);
        await tester.pumpAndSettle();
        await tester.tap(find.text('วันลา').last);
        await tester.pumpAndSettle();
        final beforeSave = await CalendarRepository(database).load(month);
        expect(beforeSave.typeFor(DateTime(2027, 2, 1))?.code, 'OFFICE');
        final confirm = find.widgetWithText(FilledButton, 'บันทึก 1 วัน');
        await tester.ensureVisible(confirm);
        await tester.pumpAndSettle();
        await tester.tap(confirm);
        await tester.pumpAndSettle();
        expect(find.text('ประเภทปัจจุบัน: วันลา'), findsOneWidget);
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
        container.dispose();
        await database.close();
      }

      final reopened = AppDatabase.forTesting(NativeDatabase(file));
      try {
        final calendar = await CalendarRepository(reopened).load(month);
        expect(calendar.typeFor(DateTime(2027, 2, 1))?.code, 'LEAVE');
        expect(calendar.typeFor(DateTime(2027, 2, 2))?.code, 'OFFICE');
      } finally {
        await reopened.close();
      }
    } finally {
      await directory.delete(recursive: true);
    }
  });

  testWidgets('Monthly income and actual receipt persist on Android', (
    tester,
  ) async {
    final cache = await getTemporaryDirectory();
    final directory = await cache.createTemp('spendflow_income_integration_');
    final file = File(
      '${directory.path}${Platform.pathSeparator}income.sqlite',
    );
    final database = AppDatabase.forTesting(NativeDatabase(file));

    Future<void> tap(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    try {
      try {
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

        await tap(find.byKey(const Key('open_monthly_income')));
        await tap(find.byKey(const Key('add_income')));
        await tester.enterText(
          find.byKey(const Key('income_title')),
          'เงินเดือน',
        );
        await tester.enterText(
          find.byKey(const Key('income_amount')),
          '1000.25',
        );
        await tap(find.byKey(const Key('save_income')));

        final plan = await database.select(database.incomePlans).getSingle();
        await tap(find.text('เงินเดือน'));
        await tap(find.byKey(ValueKey('add_income_receipt_${plan.id}')));
        await tester.enterText(find.byKey(const Key('income_amount')), '450');
        await tap(find.byKey(const Key('save_income')));

        String? total(String key) =>
            tester.widget<Text>(find.byKey(ValueKey(key))).data;
        expect(total('income_forecast'), '฿1,000.25');
        expect(total('income_received'), '฿450.00');
        expect(total('income_accrued'), '฿0.00');
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
        await database.close();
      }

      final reopened = AppDatabase.forTesting(NativeDatabase(file));
      try {
        final plan = await reopened.select(reopened.incomePlans).getSingle();
        final receipt = await reopened
            .select(reopened.incomeReceipts)
            .getSingle();
        expect(
          (plan.title, plan.amountSatang, plan.dueDate),
          ('เงินเดือน', 100025, '2027-02-28'),
        );
        expect(
          (receipt.incomePlanId, receipt.amountSatang, receipt.receivedDate),
          (plan.id, 45000, '2027-02-12'),
        );
      } finally {
        await reopened.close();
      }
    } finally {
      await directory.delete(recursive: true);
    }
  });
}
