import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'app_database.dart';

Future<File> resolveDatabaseFile({Directory? baseDirectory}) async {
  final dir = baseDirectory ?? await getApplicationDocumentsDirectory();
  final dbDir = Directory(p.join(dir.path, 'database'));
  if (!await dbDir.exists()) {
    await dbDir.create(recursive: true);
  }
  return File(p.join(dbDir.path, 'my_wardrobe.sqlite'));
}

QueryExecutor openPersistentDatabase({Directory? baseDirectory}) {
  return LazyDatabase(() async {
    final file = await resolveDatabaseFile(baseDirectory: baseDirectory);
    return NativeDatabase.createInBackground(file);
  });
}

AppDatabase openInMemoryDatabase() {
  return AppDatabase(NativeDatabase.memory());
}
