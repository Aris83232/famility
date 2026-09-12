import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'app_database.steps.dart';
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
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
      },
      onUpgrade: stepByStep(
        from1To2: (Migrator m, Schema2 schema) async {
          await m.alterTable(TableMigration(people));
        },
      ),
    );
  }

  static Future<AppDatabase> create() async {
    final directory = await getApplicationSupportDirectory();

    final databaseDirectory = Directory(p.join(directory.path, 'famility'));

    if (!databaseDirectory.existsSync()) {
      databaseDirectory.createSync(recursive: true);
    }

    final databaseFile = File(
      p.join(databaseDirectory.path, 'famility.sqlite'),
    );

    return AppDatabase(NativeDatabase.createInBackground(databaseFile));
  }
}
