import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'package:spendflow/app/router/app_routes.dart';
import 'package:spendflow/app/theme/app_colors.dart';

class RouteErrorScreen extends StatelessWidget {
  final String location;

  const RouteErrorScreen({super.key, required this.location});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('ไม่พบหน้าที่ต้องการ'),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    color: AppColors.errorBackground,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: const Icon(
                    Icons.error_outline_rounded,
                    size: 44,
                    color: AppColors.error,
                  ),
                ),

                const SizedBox(height: 24),

                Text(
                  'ไม่พบหน้าที่คุณต้องการ',
                  key: const Key('route_error_title'),
                  style: theme.textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 8),

                Text(
                  'หน้าที่คุณกำลังเปิดอาจไม่มีอยู่ '
                  'หรือยังไม่พร้อมใช้งาน',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 16),

                Text(
                  location,
                  key: const Key('route_error_location'),
                  style: theme.textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 24),

                if (context.canPop())
                  OutlinedButton(
                    onPressed: () => context.pop(),
                    child: const Text('ย้อนกลับ'),
                  ),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    key: const Key('route_error_home_button'),
                    onPressed: () {
                      context.go(AppRoutes.dashboard);
                    },
                    icon: const Icon(Icons.home_outlined),
                    label: const Text('กลับหน้าหลัก'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
