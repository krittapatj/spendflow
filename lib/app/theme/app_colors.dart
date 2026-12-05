import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  // Brand colors
  static const Color primary = Color(0xFF0D9488);
  static const Color primaryDark = Color(0xFF0F766E);
  static const Color primaryLight = Color(0xFFCCFBF1);

  static const Color secondary = Color(0xFF0F172A);

  // Background and surface
  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFF1F5F9);

  // Text colors
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);
  static const Color textMuted = Color(0xFF64748B);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // Borders
  static const Color border = Color(0xFFE2E8F0);
  static const Color borderStrong = Color(0xFFCBD5E1);

  // Income and savings
  static const Color income = Color(0xFF22C55E);
  static const Color incomeText = Color(0xFF15803D);
  static const Color incomeBackground = Color(0xFFDCFCE7);

  // Expenses
  static const Color expense = Color(0xFFEF4444);
  static const Color expenseText = Color(0xFFB91C1C);
  static const Color expenseBackground = Color(0xFFFEE2E2);

  // Pending status
  static const Color pending = Color(0xFFF59E0B);
  static const Color pendingText = Color(0xFF92400E);
  static const Color pendingBackground = Color(0xFFFEF3C7);

  // Information
  static const Color info = Color(0xFF2563EB);
  static const Color infoBackground = Color(0xFFDBEAFE);

  // Error
  static const Color error = Color(0xFFB91C1C);
  static const Color errorBackground = Color(0xFFFEE2E2);

  // Common
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color transparent = Colors.transparent;
}
