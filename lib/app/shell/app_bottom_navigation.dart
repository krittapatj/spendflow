import 'package:material_ui/material_ui.dart';

class AppBottomNavigation extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  const AppBottomNavigation({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      key: const Key('app_bottom_navigation'),

      selectedIndex: selectedIndex,

      onDestinationSelected: onDestinationSelected,

      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,

      destinations: const [
        // Branch 0: Dashboard
        NavigationDestination(
          key: Key('nav_dashboard'),
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home_rounded),
          label: 'หน้าหลัก',
          tooltip: 'หน้าหลัก',
        ),

        // Branch 1: Calendar
        NavigationDestination(
          key: Key('nav_calendar'),
          icon: Icon(Icons.calendar_month_outlined),
          selectedIcon: Icon(Icons.calendar_month_rounded),
          label: 'ปฏิทิน',
          tooltip: 'ปฏิทิน',
        ),

        // Branch 2: Expenses
        NavigationDestination(
          key: Key('nav_expenses'),
          icon: Icon(Icons.receipt_long_outlined),
          selectedIcon: Icon(Icons.receipt_long_rounded),
          label: 'รายการ',
          tooltip: 'รายการค่าใช้จ่าย',
        ),

        // Branch 3: Reports
        NavigationDestination(
          key: Key('nav_reports'),
          icon: Icon(Icons.bar_chart_outlined),
          selectedIcon: Icon(Icons.bar_chart_rounded),
          label: 'รายงาน',
          tooltip: 'รายงาน',
        ),

        // Branch 4: Settings
        NavigationDestination(
          key: Key('nav_settings'),
          icon: Icon(Icons.settings_outlined),
          selectedIcon: Icon(Icons.settings_rounded),
          label: 'ตั้งค่า',
          tooltip: 'ตั้งค่า',
        ),
      ],
    );
  }
}
