import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:spendflow/core/errors/app_exception.dart';
import 'package:spendflow/features/settings/data/backup_protection.dart';

void main() {
  late Directory temp;
  late File source, backup, restored;
  const password = 'ตัวอย่างรหัสผ่าน 1234';

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('sf_protection_');
    source = File('${temp.path}/source.sqlite');
    backup = File('${temp.path}/protected');
    restored = File('${temp.path}/restored.sqlite');
    await source.writeAsBytes([
      ...utf8.encode('SQLite format 3\x00ตัวอย่าง'),
      ...Uint8List(140000),
    ]);
  });
  tearDown(() => temp.delete(recursive: true));

  test('password-protected backups use fresh randomness and round-trip multi-chunk data', () async {
    expect(await BackupProtection.isEncrypted(source), isFalse);
    await BackupProtection.encrypt(source, backup, password);
    expect(await BackupProtection.isEncrypted(backup), isTrue);
    expect(
      latin1.decode(await backup.readAsBytes()),
      isNot(contains('SQLite format 3')),
    );
    await BackupProtection.decrypt(backup, restored, password);
    expect(await restored.readAsBytes(), await source.readAsBytes());
    final second = File('${temp.path}/second');
    await BackupProtection.encrypt(source, second, password);
    expect(await second.readAsBytes(), isNot(await backup.readAsBytes()));
  });

  test(
    'wrong password, modified ciphertext and truncated backup leave no output',
    () async {
      await BackupProtection.encrypt(source, backup, password);
      final bytes = await backup.readAsBytes();
      for (final attempt in ['wrong', 'change', 'truncate']) {
        if (attempt == 'change') {
          bytes[50] ^= 1;
          await backup.writeAsBytes(bytes);
          bytes[50] ^= 1;
        }
        if (attempt == 'truncate') {
          await backup.writeAsBytes(bytes.sublist(0, bytes.length - 1));
        }
        await expectLater(
          BackupProtection.decrypt(
            backup,
            restored,
            attempt == 'wrong' ? 'wrong' : password,
          ),
          throwsA(isA<AppException>()),
        );
        expect(await restored.exists(), isFalse);
      }
    },
  );

  test(
    'unsupported protected format never falls back to a SQLite import',
    () async {
      await backup.writeAsString('SpendFlow\x02');
      await expectLater(
        BackupProtection.isEncrypted(backup),
        throwsA(isA<AppException>()),
      );
    },
  );
}
