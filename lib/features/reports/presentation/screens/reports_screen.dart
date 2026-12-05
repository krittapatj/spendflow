import 'package:material_ui/material_ui.dart';

import 'package:spendflow/shared/widgets/feature_placeholder.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const FeaturePlaceholder(
      title: 'รายงาน',
      emptyTitle: 'ยังไม่มีข้อมูลรายงาน',
      description:
          'ดูสรุปรายรับ รายจ่าย เงินออม '
          'และเปรียบเทียบงบประมาณกับค่าใช้จ่ายจริง',
      icon: Icons.bar_chart_rounded,
    );
  }
}
