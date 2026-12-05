import 'package:drift/drift.dart';

@DataClassName('DayTypeRow')
class DayTypes extends Table {
  @override
  String get tableName => 'day_types';

  IntColumn get id => integer().autoIncrement()();

  TextColumn get code => text().withLength(min: 1, max: 50).unique()();

  TextColumn get name => text().withLength(min: 1, max: 100)();

  BoolColumn get isWorkDay => boolean().withDefault(const Constant(false))();

  BoolColumn get isSystem => boolean().withDefault(const Constant(false))();

  BoolColumn get isActive => boolean().withDefault(const Constant(true))();

  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
}
