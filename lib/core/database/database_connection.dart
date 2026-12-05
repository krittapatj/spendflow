import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'package:spendflow/core/constants/database_constants.dart';

abstract final class AppDatabaseConnection {
  static QueryExecutor open() {
    return driftDatabase(name: DatabaseConstants.databaseName);
  }
}
