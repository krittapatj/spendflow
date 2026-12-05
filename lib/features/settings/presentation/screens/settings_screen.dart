import 'package:material_ui/material_ui.dart';

import 'package:spendflow/shared/widgets/feature_placeholder.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const FeaturePlaceholder(
      title: 'ตั้งค่า',
      emptyTitle: 'การตั้งค่า SpendFlow',
      description:
          'จัดการหมวดหมู่ การสำรองข้อมูล '
          'และการตั้งค่าทั่วไปของแอป',
      icon: Icons.settings_outlined,
      showMonthSelector: false,
    );
  }
}
