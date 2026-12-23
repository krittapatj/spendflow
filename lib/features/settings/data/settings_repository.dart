import 'package:drift/drift.dart';
import 'package:spendflow/core/database/app_database.dart';
import 'package:spendflow/core/errors/app_exception.dart';
import 'package:spendflow/features/calendar/data/calendar_repository.dart';

final class AppPreferences {
  const AppPreferences({
    required this.defaultPayer,
    required this.weekStartsSunday,
  });
  static const defaults = AppPreferences(
    defaultPayer: 'แม่',
    weekStartsSunday: false,
  );
  final String defaultPayer;
  final bool weekStartsSunday;
}

typedef SettingsCatalog = ({
  List<ExpenseCategoryRow> categories,
  List<DayTypeRow> dayTypes,
});

class SettingsRepository {
  const SettingsRepository(this._database, this._calendar);
  static const _payerKey = 'default_family_payer';
  static const _startKey = 'week_starts_sunday';

  final AppDatabase _database;
  final CalendarRepository _calendar;

  Stream<AppPreferences> watchPreferences() =>
      _database.appSettingsDao.watchAll().map((rows) {
        final values = {for (final row in rows) row.key: row.value};
        final payer = values[_payerKey]?.trim();
        return AppPreferences(
          defaultPayer: payer == null || payer.isEmpty
              ? AppPreferences.defaults.defaultPayer
              : payer,
          weekStartsSunday: values[_startKey] == 'true',
        );
      });

  Future<void> savePreferences({
    required String payer,
    required bool startsOnSunday,
  }) {
    final name = _name(payer);
    return _database.transaction(() async {
      await _database.appSettingsDao.setValue(_payerKey, name);
      await _database.appSettingsDao.setValue(
        _startKey,
        startsOnSunday.toString(),
      );
    });
  }

  Future<SettingsCatalog> loadCatalog() => _database.transaction(() async {
    final categories = await (_database.select(
      _database.expenseCategories,
    )..orderBy([(row) => OrderingTerm.asc(row.name)])).get();
    final dayTypes =
        await (_database.select(_database.dayTypes)..orderBy([
              (row) => OrderingTerm.asc(row.sortOrder),
              (row) => OrderingTerm.asc(row.id),
            ]))
            .get();
    return (categories: categories, dayTypes: dayTypes);
  });

  Future<void> saveCategory(String title, {int? id}) async {
    final name = _name(title);
    final table = _database.expenseCategories;
    await _database.transaction(() async {
      final duplicate = await (_database.select(
        table,
      )..where((row) => row.name.equals(name))).getSingleOrNull();
      if (duplicate != null && duplicate.id != id) {
        throw const AppException('มีหมวดหมู่ชื่อนี้อยู่แล้ว');
      }
      if (id == null) {
        await _database
            .into(table)
            .insert(ExpenseCategoriesCompanion.insert(name: name));
        return;
      }
      final existing = await (_database.select(
        table,
      )..where((row) => row.id.equals(id))).getSingleOrNull();
      if (existing == null) throw const AppException('ไม่พบหมวดหมู่');
      await (_database.update(table)..where((row) => row.id.equals(id))).write(
        ExpenseCategoriesCompanion(name: Value(name)),
      );
      await (_database.update(_database.expenseRecords)
            ..where((row) => row.category.equals(existing.name)))
          .write(ExpenseRecordsCompanion(category: Value(name)));
    });
  }

  Future<void> saveDayType(
    String title, {
    required bool isWorkDay,
    required bool isActive,
    DayTypeRow? row,
  }) async {
    final name = _name(title);
    if (row == null) {
      await _calendar.createDayType(name, isWorkDay: isWorkDay);
      return;
    }
    await (_database.update(
      _database.dayTypes,
    )..where((type) => type.id.equals(row.id))).write(
      DayTypesCompanion(
        name: Value(name),
        isWorkDay: Value(isWorkDay),
        isActive: Value(row.isSystem || isActive),
      ),
    );
  }

  String _name(String value) {
    final text = value.trim();
    if (text.isEmpty || text.length > 100) {
      throw const AppException('ระบุชื่อ 1–100 ตัวอักษร');
    }
    return text;
  }
}
