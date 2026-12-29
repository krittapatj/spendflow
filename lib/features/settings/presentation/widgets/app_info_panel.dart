import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'package:spendflow/core/constants/app_constants.dart';
import 'package:spendflow/shared/widgets/flow_ui.dart';

final packageInfoProvider = FutureProvider<PackageInfo?>((ref) async {
  try {
    return await PackageInfo.fromPlatform();
  } on PlatformException {
    return null;
  } on MissingPluginException {
    return null;
  }
});

class AppInfoPanel extends ConsumerWidget {
  const AppInfoPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final info = ref.watch(packageInfoProvider);
    final package = info.value;
    final theme = Theme.of(context);
    final version = package == null || package.version.isEmpty
        ? null
        : [
            package.version,
            if (package.buildNumber.isNotEmpty)
              '(Build ${package.buildNumber})',
          ].join(' ');
    const icon = ClipRRect(
      borderRadius: BorderRadius.all(Radius.circular(13)),
      child: Image(
        image: AssetImage('assets/icons/morning_river.png'),
        width: 52,
        height: 52,
        excludeFromSemantics: true,
      ),
    );
    return FlowPanel('เกี่ยวกับแอป', [
      Row(
        children: [
          icon,
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppConstants.appName,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  info.isLoading
                      ? 'กำลังอ่านเวอร์ชัน'
                      : version == null
                      ? 'อ่านเวอร์ชันไม่ได้'
                      : 'เวอร์ชัน $version',
                  key: const Key('installed_app_version'),
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
      flowGap,
      Text(AppConstants.appSlogan, style: theme.textTheme.bodyMedium),
      const SizedBox(height: 4),
      const Text('ใช้งานออฟไลน์ • จัดเก็บข้อมูลในอุปกรณ์นี้'),
      const Divider(height: 24),
      FlowLink(
        Icons.article_outlined,
        'สิทธิ์การใช้งาน',
        'ไลบรารีและซอฟต์แวร์โอเพนซอร์ส',
        () => showLicensePage(
          context: context,
          applicationName: AppConstants.appName,
          applicationVersion: version,
          applicationIcon: icon,
          useRootNavigator: true,
        ),
      ),
    ]);
  }
}
