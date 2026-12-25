import 'package:material_ui/material_ui.dart';

import 'package:spendflow/core/utils/date_utils.dart';
import 'package:spendflow/features/monthly_plan/domain/entities/family_mode.dart';
import 'package:spendflow/features/monthly_plan/domain/entities/monthly_plan.dart';

class MonthlyPlanCard extends StatelessWidget {
  final MonthlyPlan plan;
  final VoidCallback onOpen;
  final VoidCallback onEdit;
  final VoidCallback? onDelete;

  const MonthlyPlanCard({
    super.key,
    required this.plan,
    required this.onOpen,
    required this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final notes = plan.notes;
    return Card(
      child: ListTile(
        key: ValueKey('open_monthly_plan_${plan.id}'),
        onTap: onOpen,
        contentPadding: const EdgeInsetsDirectional.only(start: 16, end: 4),
        title: Text(AppDateUtils.formatThaiMonth(plan.yearMonth)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(plan.familyMode.label),
            if (plan.familyMode != FamilyMode.selfPaid)
              Text(
                'ผู้สนับสนุน: ${plan.familyPayerName}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            if (notes != null)
              Text(notes, maxLines: 2, overflow: TextOverflow.ellipsis),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              key: ValueKey('edit_monthly_plan_${plan.id}'),
              tooltip: 'แก้ไขแผน',
              onPressed: onEdit,
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              key: ValueKey('delete_monthly_plan_${plan.id}'),
              tooltip: 'ลบแผน',
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline),
            ),
          ],
        ),
      ),
    );
  }
}
