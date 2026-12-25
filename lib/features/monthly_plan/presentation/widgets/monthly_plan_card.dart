import 'package:material_ui/material_ui.dart';

import 'package:spendflow/core/utils/date_utils.dart';
import 'package:spendflow/features/monthly_plan/domain/entities/family_mode.dart';
import 'package:spendflow/features/monthly_plan/domain/entities/monthly_plan.dart';

class MonthlyPlanCard extends StatelessWidget {
  final MonthlyPlan plan;
  final VoidCallback onOpen;
  final VoidCallback onEdit;

  const MonthlyPlanCard({
    super.key,
    required this.plan,
    required this.onOpen,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final notes = plan.notes;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              onTap: onOpen,
              leading: const Icon(Icons.calendar_month_outlined),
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
            ),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                FilledButton(
                  key: ValueKey('open_monthly_plan_${plan.id}'),
                  onPressed: onOpen,
                  child: const Text('เปิดแผน'),
                ),
                OutlinedButton(
                  key: ValueKey('edit_monthly_plan_${plan.id}'),
                  onPressed: onEdit,
                  child: const Text('แก้ไข'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
