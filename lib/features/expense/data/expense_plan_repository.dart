import 'package:drift/drift.dart';
import 'package:spendflow/core/database/app_database.dart';
import 'package:spendflow/core/errors/app_exception.dart';
import 'package:spendflow/core/utils/date_utils.dart';
import 'package:spendflow/features/calendar/data/calendar_repository.dart';
import 'package:spendflow/features/expense/domain/expense_planner.dart';
import 'package:spendflow/shared/domain/value_objects/money.dart';
import 'package:spendflow/shared/domain/value_objects/year_month.dart';

typedef ExpenseEntry = ({
  ExpensePlanRow plan,
  String category,
  List<ExpensePlanVersion> versions,
  List<PlannedExpense> occurrences,
});

typedef ExpenseMonth = ({
  int? planId,
  List<DayTypeRow> dayTypes,
  List<String> categories,
  List<ExpenseEntry> entries,
});

class ExpensePlanRepository {
  const ExpensePlanRepository(this.database, this.calendarRepository);

  final AppDatabase database;
  final CalendarRepository calendarRepository;

  Future<ExpenseMonth> load(YearMonth month) => database.transaction(() async {
    final calendar = await calendarRepository.load(month);
    final categories = await (database.select(
      database.expenseCategories,
    )..orderBy([(row) => OrderingTerm.asc(row.name)])).get();
    final planId = calendar.planId;
    final plans = planId == null
        ? <ExpensePlanRow>[]
        : await (database.select(database.expensePlans)
                ..where((row) => row.monthlyPlanId.equals(planId))
                ..orderBy([(row) => OrderingTerm.asc(row.id)]))
              .get();
    final planIds = plans.map((plan) => plan.id);
    final versions = plans.isEmpty
        ? <ExpenseVersionRow>[]
        : await (database.select(database.expensePlanVersions)
                ..where((row) => row.expensePlanId.isIn(planIds))
                ..orderBy([(row) => OrderingTerm.asc(row.effectiveFrom)]))
              .get();
    final versionIds = versions.map((version) => version.id);
    final rules = versions.isEmpty
        ? <ExpenseRuleRow>[]
        : await (database.select(
            database.expensePlanRules,
          )..where((row) => row.versionId.isIn(versionIds))).get();

    final categoryNames = {for (final row in categories) row.id: row.name};
    final rulesByVersion = <int, Map<int, ExpenseTerms>>{};
    for (final row in rules) {
      (rulesByVersion[row.versionId] ??= {})[row.dayTypeId] = (
        amount: Money.fromSatang(row.amountSatang),
        payer: ExpensePayer.values.byName(row.payer),
      );
    }
    final versionsByPlan = <int, List<ExpensePlanVersion>>{};
    for (final row in versions) {
      final version = ExpensePlanVersion(
        effectiveFrom: DateTime.parse(row.effectiveFrom),
        rule: row.isActive
            ? _readRule(row, rulesByVersion[row.id] ?? const {})
            : null,
      );
      (versionsByPlan[row.expensePlanId] ??= []).add(version);
    }

    final entries = <ExpenseEntry>[];
    for (final plan in plans) {
      final history = versionsByPlan[plan.id] ?? const <ExpensePlanVersion>[];
      entries.add((
        plan: plan,
        category: categoryNames[plan.categoryId]!,
        versions: history,
        occurrences: ExpensePlanner.project(
          month: month,
          versions: history,
          dayTypeFor: (date) => calendar.typeFor(date)?.id,
        ),
      ));
    }
    return (
      planId: planId,
      dayTypes: calendar.dayTypes,
      categories: categories.map((row) => row.name).toList(),
      entries: entries,
    );
  });

  ExpenseRule _readRule(ExpenseVersionRow row, Map<int, ExpenseTerms> terms) {
    final amount = row.defaultSatang;
    final weekdaysMask = row.weekdaysMask;
    return ExpenseRule(
      kind: ExpenseKind.values.byName(row.kind!),
      startsOn: DateTime.parse(row.startsOn!),
      endsOn: row.endsOn == null ? null : DateTime.parse(row.endsOn!),
      defaultTerms: amount == null
          ? null
          : (
              amount: Money.fromSatang(amount),
              payer: ExpensePayer.values.byName(row.defaultPayer!),
            ),
      termsByDayType: terms,
      weekdays: weekdaysMask == null
          ? null
          : {
              for (var day = DateTime.monday; day <= DateTime.sunday; day++)
                if ((weekdaysMask & (1 << day)) != 0) day,
            },
    );
  }

  Future<void> save({
    required int monthlyPlanId,
    required String name,
    required String category,
    required ExpensePlanVersion version,
    int? id,
  }) async {
    final title = name.trim();
    final categoryName = category.trim();
    if (title.isEmpty ||
        title.length > 100 ||
        categoryName.isEmpty ||
        categoryName.length > 100) {
      throw const AppException('ระบุชื่อและหมวดหมู่ 1–100 ตัวอักษร');
    }
    await database.transaction(() async {
      final monthPlan = await database.monthlyPlanDao.getById(monthlyPlanId);
      if (monthPlan == null) throw const AppException('ไม่พบแผนรายเดือน');
      final month = YearMonth(year: monthPlan.year, month: monthPlan.month);
      final rule = version.rule;
      final end = rule?.endsOn;
      if (!month.contains(version.effectiveFrom) ||
          (rule != null && !month.contains(rule.startsOn)) ||
          (end != null && !month.contains(end))) {
        throw const AppException('เลือกวันที่ภายในเดือนของแผน');
      }

      final categoryTable = database.expenseCategories;
      await database
          .into(categoryTable)
          .insert(
            ExpenseCategoriesCompanion.insert(name: categoryName),
            mode: InsertMode.insertOrIgnore,
          );
      final categoryRow = await (database.select(
        categoryTable,
      )..where((row) => row.name.equals(categoryName))).getSingle();
      final planTable = database.expensePlans;
      final data = ExpensePlansCompanion.insert(
        monthlyPlanId: monthlyPlanId,
        categoryId: categoryRow.id,
        name: title,
      );
      final int planId;
      if (id == null) {
        planId = await database.into(planTable).insert(data);
      } else {
        final changed =
            await (database.update(planTable)..where(
                  (row) =>
                      row.id.equals(id) &
                      row.monthlyPlanId.equals(monthlyPlanId),
                ))
                .write(data);
        if (changed == 0) throw const AppException('ไม่พบแผนรายจ่าย');
        planId = id;
      }
      await _saveVersion(planId, version);
    });
  }

  Future<void> _saveVersion(int planId, ExpensePlanVersion version) async {
    final rule = version.rule;
    final weekdays = rule?.weekdays;
    final date = AppDateUtils.toIsoDate(version.effectiveFrom);
    final changes = ExpensePlanVersionsCompanion.insert(
      expensePlanId: planId,
      effectiveFrom: date,
      isActive: rule != null,
      kind: Value(rule?.kind.name),
      startsOn: Value(
        rule == null ? null : AppDateUtils.toIsoDate(rule.startsOn),
      ),
      endsOn: Value(
        rule?.endsOn == null ? null : AppDateUtils.toIsoDate(rule!.endsOn!),
      ),
      weekdaysMask: Value(
        weekdays?.fold<int>(0, (mask, day) => mask | (1 << day)),
      ),
      defaultSatang: Value(rule?.defaultTerms?.amount.satang),
      defaultPayer: Value(rule?.defaultTerms?.payer.name),
    );
    final versionTable = database.expensePlanVersions;
    if (rule == null) {
      await (database.delete(versionTable)..where(
            (row) =>
                row.expensePlanId.equals(planId) &
                row.effectiveFrom.isBiggerThanValue(date),
          ))
          .go();
    }
    final existing =
        await (database.select(versionTable)..where(
              (row) =>
                  row.expensePlanId.equals(planId) &
                  row.effectiveFrom.equals(date),
            ))
            .getSingleOrNull();
    final int versionId;
    if (existing == null) {
      versionId = await database.into(versionTable).insert(changes);
    } else {
      versionId = existing.id;
      await (database.update(
        versionTable,
      )..where((row) => row.id.equals(versionId))).write(changes);
    }

    final table = database.expensePlanRules;
    await (database.delete(
      table,
    )..where((row) => row.versionId.equals(versionId))).go();
    if (rule != null) {
      await database.batch((batch) {
        batch.insertAll(table, [
          for (final entry in rule.termsByDayType.entries)
            ExpensePlanRulesCompanion.insert(
              versionId: versionId,
              dayTypeId: entry.key,
              amountSatang: entry.value.amount.satang,
              payer: entry.value.payer.name,
            ),
        ]);
      });
    }
  }

  Future<void> delete(int id) async {
    await (database.delete(
      database.expensePlans,
    )..where((row) => row.id.equals(id))).go();
  }
}
