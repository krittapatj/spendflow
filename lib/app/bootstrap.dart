import 'package:flutter/widgets.dart';

import 'package:spendflow/app/app.dart';
import 'package:spendflow/app/dependencies.dart';
import 'package:spendflow/features/expense/presentation/expense_tracking_lifecycle.dart';

void bootstrap() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    AppDependencies.createScope(
      child: const ExpenseTrackingLifecycle(child: SpendFlowApp()),
    ),
  );
}
