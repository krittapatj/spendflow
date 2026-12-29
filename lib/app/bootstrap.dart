import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'package:spendflow/app/app.dart';
import 'package:spendflow/app/dependencies.dart';
import 'package:spendflow/app/error_reporting.dart';
import 'package:spendflow/app/launch_splash.dart';
import 'package:spendflow/features/expense/presentation/expense_tracking_lifecycle.dart';
import 'package:spendflow/features/settings/data/backup_cache.dart';

Future<void> bootstrap() async {
  final binding = WidgetsFlutterBinding.ensureInitialized();
  if (!kDebugMode) installPrivateErrorHandlers();
  await BackupCache.cleanAbandoned();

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
