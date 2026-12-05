import 'package:flutter/widgets.dart';

import 'package:spendflow/app/app.dart';
import 'package:spendflow/app/dependencies.dart';

void bootstrap() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(AppDependencies.createScope(child: const SpendFlowApp()));
}
