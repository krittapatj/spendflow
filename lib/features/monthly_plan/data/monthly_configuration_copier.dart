import 'dart:math' as math;

import 'package:drift/drift.dart';
import 'package:spendflow/core/database/app_database.dart';
import 'package:spendflow/core/utils/date_utils.dart';
import 'package:spendflow/features/expense/domain/expense_planner.dart';
import 'package:spendflow/features/income/domain/income_models.dart';
import 'package:spendflow/shared/domain/value_objects/year_month.dart';

/// Copies recurring configuration with new plan IDs inside the caller's transaction.
class MonthlyConfigurationCopier {
  const MonthlyConfigurationCopier(this._database);

  final AppDatabase _database;

  Future<void> copy(MonthlyPlanRow source, MonthlyPlanRow destination) async {
    final month = YearMonth(year: destination.year, month: destination.month);
    final weekly = await (_database.select(
      _database.calendarWeekdays,
    )..where((row) => row.monthlyPlanId.equals(source.id))).get();
    await _database.batch((batch) {
      batch.insertAll(_database.calendarWeekdays, [
        for (final row in weekly)
          CalendarWeekdaysCompanion.insert(
            monthlyPlanId: destination.id,
            weekday: row.weekday,
            dayTypeId: row.dayTypeId,
          ),
      ]);
    });
    await _copyIncome(source.id, destination.id, month);
    await _copyExpenses(source, destination.id, month);
  }

  Future<void> _copyIncome(int source, int destination, YearMonth month) async {
    final rows =
        await (_database.select(_database.incomePlans)..where(
              (row) =>
                  row.monthlyPlanId.equals(source) &
                  row.isActive.equals(true) &
                  row.kind.equals(IncomeKind.oneTime.name).not(),
            ))
            .get();
    for (final row in rows) {
      final id = await _database
          .into(_database.incomePlans)
          .insert(
            IncomePlansCompanion.insert(
              monthlyPlanId: destination,
              title: row.title,
              kind: row.kind,
              amountSatang: row.amountSatang,
              dueDate: Value(_dateInMonth(row.dueDate, month)),
              allWorkdays: Value(row.allWorkdays),
              isFamilySupport: Value(row.isFamilySupport),
            ),
          );
      final types = await (_database.select(
        _database.incomePlanDayTypes,
      )..where((type) => type.incomePlanId.equals(row.id))).get();
      await _database.batch((batch) {
        batch.insertAll(_database.incomePlanDayTypes, [
          for (final type in types)
            IncomePlanDayTypesCompanion.insert(
              incomePlanId: id,
              dayTypeId: type.dayTypeId,
            ),
        ]);
      });
    }
  }

  Future<void> _copyExpenses(
    MonthlyPlanRow source,
    int destination,
    YearMonth month,
  ) async {
    final original = YearMonth(year: source.year, month: source.month);
    final plans = await (_database.select(
      _database.expensePlans,
    )..where((row) => row.monthlyPlanId.equals(source.id))).get();
    for (final plan in plans) {
      final version =
          await (_database.select(_database.expensePlanVersions)
                ..where((row) => row.expensePlanId.equals(plan.id))
                ..orderBy([(row) => OrderingTerm.desc(row.effectiveFrom)])
                ..limit(1))
              .getSingleOrNull();
      if (version == null ||
          !version.isActive ||
          version.kind == ExpenseKind.oneTime.name) {
        continue;
      }

      final fullMonth =
          version.startsOn == AppDateUtils.toIsoDate(original.firstDay) &&
          version.endsOn == AppDateUtils.toIsoDate(original.lastDay);
      final planId = await _database
          .into(_database.expensePlans)
          .insert(
            ExpensePlansCompanion.insert(
              monthlyPlanId: destination,
              categoryId: plan.categoryId,
              name: plan.name,
            ),
          );
      final versionId = await _database
          .into(_database.expensePlanVersions)
          .insert(
            ExpensePlanVersionsCompanion.insert(
              expensePlanId: planId,
              effectiveFrom: AppDateUtils.toIsoDate(month.firstDay),
              isActive: true,
              kind: Value(version.kind),
              startsOn: Value(_dateInMonth(version.startsOn, month)),
              endsOn: Value(
                fullMonth
                    ? AppDateUtils.toIsoDate(month.lastDay)
                    : _dateInMonth(version.endsOn, month),
              ),
              weekdaysMask: Value(version.weekdaysMask),
              defaultSatang: Value(version.defaultSatang),
              defaultPayer: Value(version.defaultPayer),
            ),
          );
      final rules = await (_database.select(
        _database.expensePlanRules,
      )..where((row) => row.versionId.equals(version.id))).get();
      await _database.batch((batch) {
        batch.insertAll(_database.expensePlanRules, [
          for (final rule in rules)
            ExpensePlanRulesCompanion.insert(
              versionId: versionId,
              dayTypeId: rule.dayTypeId,
              payer: rule.payer,
              amountSatang: rule.amountSatang,
            ),
        ]);
      });
    }
  }

  String? _dateInMonth(String? original, YearMonth target) {
    if (original == null) return null;
    final day = math.min(DateTime.parse(original).day, target.daysInMonth);
    return AppDateUtils.toIsoDate(DateTime(target.year, target.month, day));
  }
}
