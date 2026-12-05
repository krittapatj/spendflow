import 'package:material_ui/material_ui.dart';

import 'package:spendflow/shared/widgets/feature_placeholder.dart';

class CalendarScreen extends StatelessWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const FeaturePlaceholder(
      title: 'ปฏิทิน',
      emptyTitle: 'ยังไม่มีข้อมูลปฏิทิน',
      description:
          'จัดการวันทำงาน วันหยุด '
          'และประเภทของวันในแต่ละเดือน',
      icon: Icons.calendar_month_outlined,
    );
  }
}
