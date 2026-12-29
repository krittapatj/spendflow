import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

String androidXml(String path) =>
    File('android/app/src/main/$path')
        .readAsStringSync()
        .replaceAll(RegExp(r'<!--.*?-->', dotAll: true), '');

void main() {
  test('production manifest disables automatic backups and broad access', () {
    final manifest = androidXml('AndroidManifest.xml');
    expect(manifest, contains('android:allowBackup="false"'));
    expect(manifest, contains('android:fullBackupContent="false"'));
    expect(
      manifest,
      contains('android:dataExtractionRules="@xml/data_extraction_rules"'),
    );
    for (final permission in [
      'INTERNET',
      'READ_EXTERNAL_STORAGE',
      'WRITE_EXTERNAL_STORAGE',
      'MANAGE_EXTERNAL_STORAGE',
    ]) {
      expect(manifest, isNot(contains('android.permission.$permission')));
    }
  });

  for (final mode in ['cloud-backup', 'device-transfer']) {
    test('Android 12+ excludes all SpendFlow data from $mode', () {
      final rules = androidXml('res/xml/data_extraction_rules.xml');
      final block = RegExp(
        '<$mode\\b[^>]*>(.*?)</$mode>',
        dotAll: true,
      ).firstMatch(rules)?.group(1);
      expect(block, isNotNull);
      final exclusions = RegExp(r'<exclude\b[^>]*>')
          .allMatches(block!)
          .map((tag) => tag[0]!)
          .where((tag) => tag.contains('path="."'));
      for (final domain in [
        'root',
        'file',
        'database',
        'sharedpref',
        'external',
        'device_root',
        'device_file',
        'device_database',
        'device_sharedpref',
      ]) {
        expect(exclusions, anyElement(contains('domain="$domain"')));
      }
    });
  }
}
