// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'monthly_plan_dao.dart';

// ignore_for_file: type=lint
mixin _$MonthlyPlanDaoMixin on DatabaseAccessor<AppDatabase> {
  $MonthlyPlansTable get monthlyPlans => attachedDatabase.monthlyPlans;
  MonthlyPlanDaoManager get managers => MonthlyPlanDaoManager(this);
}

class MonthlyPlanDaoManager {
  final _$MonthlyPlanDaoMixin _db;
  MonthlyPlanDaoManager(this._db);
  $$MonthlyPlansTableTableManager get monthlyPlans =>
      $$MonthlyPlansTableTableManager(_db.attachedDatabase, _db.monthlyPlans);
}
