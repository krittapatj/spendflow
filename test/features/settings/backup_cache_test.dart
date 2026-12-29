import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:spendflow/features/settings/data/backup_cache.dart';

void main() {
  test(
    'launch cleanup only removes abandoned SpendFlow backup workspaces',
    () async {
      final cache = await Directory.systemTemp.createTemp('sf_cache_');
      addTearDown(() => cache.delete(recursive: true));
      for (final prefix in ['spendflow_export_', 'spendflow_import_']) {
        final work = await cache.createTemp(prefix);
        final inner = await work.createTemp('spendflow_restore_');
        await File('${inner.path}/snapshot.sqlite').writeAsString('temporary');
      }
      final other = await cache.createTemp('other_');
      final retained = File('${cache.path}/spendflow_export_keep');
      await retained.writeAsString('keep');
      await BackupCache.cleanAbandoned(cache: cache);
      expect(await cache.list().toList(), hasLength(2));
      expect(await other.exists(), isTrue);
      expect(await retained.readAsString(), 'keep');
    },
  );
}
