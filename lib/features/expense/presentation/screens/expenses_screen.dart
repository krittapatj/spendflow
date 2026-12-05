import 'package:material_ui/material_ui.dart';

import 'package:spendflow/shared/widgets/feature_placeholder.dart';

class ExpensesScreen extends StatelessWidget {
  const ExpensesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const FeaturePlaceholder(
      title: 'รายการ',
      emptyTitle: 'ยังไม่มีรายการค่าใช้จ่าย',
      description:
          'วางแผนค่าใช้จ่าย '
          'และบันทึกค่าใช้จ่ายรายวันของคุณ',
      icon: Icons.receipt_long_outlined,
    );
  }
}
