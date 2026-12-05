import 'package:drift/drift.dart';

@DataClassName('MonthlyPlanRow')
class MonthlyPlans extends Table {
  @override
  String get tableName => 'monthly_plans';

  IntColumn get id => integer().autoIncrement()();

  // ignore: recursive_getters
  IntColumn get year => integer().check(year.isBetweenValues(1, 9999))();

  // ignore: recursive_getters
  IntColumn get month => integer().check(month.isBetweenValues(1, 12))();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<Set<Column>> get uniqueKeys => [
    {year, month},
  ];
}
