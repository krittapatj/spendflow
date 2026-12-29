import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spendflow/features/settings/presentation/providers/database_status_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'package:spendflow/app/router/app_routes.dart';

import 'package:spendflow/features/settings/presentation/widgets/database_status_card.dart';
import 'package:spendflow/shared/widgets/flow_ui.dart';
import 'package:spendflow/core/constants/app_constants.dart';
import 'package:spendflow/features/settings/presentation/widgets/app_info_panel.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final health = ref
        .watch(databaseStatusProvider)
        .when(
          data: (d) => d.isHealthy && d.foreignKeysEnabled
              ? 'พร้อมใช้งาน'
              : 'ตรวจพบปัญหา',
          error: (_, _) => 'ตรวจสอบไม่สำเร็จ',
          loading: () => 'กำลังตรวจสอบ',
        );
    void manage(String section) =>
        context.push('${AppRoutes.categories}?section=$section');

    return Scaffold(
      appBar: AppBar(title: const Text('ตั้งค่า')),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: ListView(
              padding: const EdgeInsets.all(14),
              children: [
                FlowColumns(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      FlowPanel('การตั้งค่า ${AppConstants.appName}', [
                        FlowLink(
                          Icons.tune,
                          'ค่าตั้งต้น',
                          'ผู้สนับสนุนและวันเริ่มสัปดาห์',
                          () => manage('defaults'),
                        ),
                        FlowLink(
                          Icons.folder_outlined,
                          'จัดการแผนรายเดือน',
                          'เลือก สร้าง หรือแก้ไข',
                          () => context.push(AppRoutes.monthlyPlans),
                        ),
                      ]),
                      flowGap,
                      FlowPanel('จัดกลุ่ม', [
                        FlowLink(
                          Icons.restaurant_outlined,
                          'หมวดหมู่รายจ่าย',
                          'จัดการหมวดหมู่',
                          () => manage('categories'),
                          warm: true,
                        ),
                        FlowLink(
                          Icons.calendar_month_outlined,
                          'ประเภทวัน',
                          'วันทำงานและวันหยุด',
                          () => manage('days'),
                        ),
                      ]),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      FlowPanel('ข้อมูลของฉัน', [
                        FlowLink(
                          Icons.backup_outlined,
                          'สำรองและกู้คืนข้อมูล',
                          'จัดการไฟล์สำรองในเครื่อง',
                          () => context.push(AppRoutes.backupRestore),
                        ),
                        FlowLink(
                          Icons.storage_rounded,
                          'ฐานข้อมูลในเครื่อง',
                          health,
                          () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => Scaffold(
                                appBar: AppBar(
                                  title: const Text('ฐานข้อมูลในเครื่อง'),
                                ),
                                body: SafeArea(
                                  child: Center(
                                    child: SingleChildScrollView(
                                      padding: EdgeInsets.all(16),
                                      child: ConstrainedBox(
                                        constraints: BoxConstraints(
                                          maxWidth: 560,
                                        ),
                                        child: DatabaseStatusCard(),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ]),
                      flowGap,
                      const AppInfoPanel(),
                    ],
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
