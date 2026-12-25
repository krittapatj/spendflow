import 'package:flutter/widgets.dart';

import 'package:spendflow/app/app.dart';
import 'package:spendflow/app/dependencies.dart';
import 'package:spendflow/app/launch_splash.dart';
import 'package:spendflow/features/expense/presentation/expense_tracking_lifecycle.dart';

void bootstrap() {
  final binding = WidgetsFlutterBinding.ensureInitialized();

  runApp(
    AppDependencies.createScope(
      child: ExpenseTrackingLifecycle(
        child: LaunchSplash(
          firstFrame: binding.waitUntilFirstFrameRasterized,
          child: const SpendFlowApp(),
        ),
      ),
    ),
  );
}
