import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'package:spendflow/app/theme/app_theme.dart';
import 'package:spendflow/app/theme/theme_preview_screen.dart';
import 'package:spendflow/core/constants/app_constants.dart';

class SpendFlowApp extends StatelessWidget {
  const SpendFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,

      debugShowCheckedModeBanner: false,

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

      // Temporary preview screen
      home: const ThemePreviewScreen(),
    );
  }
}
