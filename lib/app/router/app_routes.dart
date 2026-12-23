abstract final class AppRoutes {
  // Root
  static const String root = '/';

  // Main navigation
  static const String dashboard = '/dashboard';
  static const String calendar = '/calendar';
  static const String expenses = '/expenses';
  static const String reports = '/reports';
  static const String settings = '/settings';

  // Monthly plan
  static const String monthlyPlans = '/monthly-plans';
  static const String monthlyPlanCreateSegment = 'create';
  static const String monthlyPlanEditSegment = ':id/edit';
  static const String createMonthlyPlan =
      '$monthlyPlans/$monthlyPlanCreateSegment';
  static const String editMonthlyPlan = '$monthlyPlans/$monthlyPlanEditSegment';

  static String monthlyPlanEditLocation(int id) => '$monthlyPlans/$id/edit';

  // Income
  static const String income = '/income';
  static const String createIncome = '/income/create';
  static const String editIncome = '/income/:id/edit';
  static const String incomeReceipts = '/income/receipts';

  // Calendar
  static const String calendarSettings = '/calendar/settings';

  // Expense planning
  static const String expensePlans = '/expense-plans';
  static const String createExpensePlan = '/expense-plans/create';
  static const String editExpensePlan = '/expense-plans/:id/edit';

  // Daily expenses
  static const String dailyExpenses = '/daily-expenses';
  static const String createExpense = '/expenses/create';
  static const String editExpense = '/expenses/:id/edit';

  // Budget
  static const String budget = '/budget';

  // Family settlement
  static const String family = '/family';
  static const String familyPayment = '/family/payment';

  // Settings
  static const String categories = '/settings/categories';
  static const String backupRestore = '/settings/backup';

  // Main branch paths
  static const List<String> mainRoutes = [
    dashboard,
    calendar,
    expenses,
    reports,
    settings,
  ];
}
