import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

QueryExecutor openStrongsStoreExecutor() {
  return LazyDatabase(() async {
    final dir = await getApplicationSupportDirectory();
    final dbDir = Directory(p.join(dir.path, 'database'));
    if (!await dbDir.exists()) await dbDir.create(recursive: true);
    // In the background: an import writes about 14,000 rows.
    return NativeDatabase.createInBackground(
      File(p.join(dbDir.path, 'strongs.sqlite')),
      setup: (db) => db.execute('PRAGMA journal_mode=WAL;'),
    );
  });
}
