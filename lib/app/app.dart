import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:spendflow/app/router/router_provider.dart';
import 'package:spendflow/app/theme/app_theme.dart';
import 'package:spendflow/core/constants/app_constants.dart';

class SpendFlowApp extends ConsumerWidget {
  const SpendFlowApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: AppConstants.appName,

      debugShowCheckedModeBanner: false,

      // Navigation
      routerConfig: router,

      // Theme
      theme: AppTheme.lightTheme,
      themeMode: ThemeMode.light,

      // Localization
      locale: const Locale('th', 'TH'),

      supportedLocales: const [Locale('th', 'TH'), Locale('en', 'US')],

      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    );
  }
}
