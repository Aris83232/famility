import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Families,
    People,
    ParentRelationships,
    PartnerRelationships,
    RelationshipEvents,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 1;

  static Future<AppDatabase> create() async {
    final directory = await getApplicationSupportDirectory();

    final databaseDirectory = Directory(
      p.join(directory.path, 'famility'),
    );

    if (!databaseDirectory.existsSync()) {
      databaseDirectory.createSync(recursive: true);
    }

    final databaseFile = File(
      p.join(databaseDirectory.path, 'famility.sqlite'),
    );

    return AppDatabase(
      NativeDatabase.createInBackground(databaseFile),
    );
  }
}