import 'package:drift/drift.dart' as drift;
import 'package:drift_dev/api/migrations_native.dart';
import 'package:famility/data/database/app_database.dart';
import 'package:flutter_test/flutter_test.dart';

import 'generated/schema.dart';
import 'generated/schema_v1.dart' as v1;
import 'generated/schema_v2.dart' as v2;

void main() {
  drift.driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late SchemaVerifier verifier;

  setUpAll(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  group('simple database migrations', () {
    const versions = GeneratedHelper.versions;

    for (final (i, fromVersion) in versions.indexed) {
      group('from $fromVersion', () {
        for (final toVersion in versions.skip(i + 1)) {
          test('to $toVersion', () async {
            final schema = await verifier.schemaAt(fromVersion);
            final db = AppDatabase(schema.newConnection());

            await verifier.migrateAndValidate(db, toVersion);

            await db.close();
          });
        }
      });
    }
  });

  test('migration from v1 to v2 preserves existing data', () async {
    final createdAt = DateTime.utc(2026, 1, 1, 10, 0, 0);
    final updatedAt = DateTime.utc(2026, 1, 2, 10, 0, 0);

    const familyId = 'family-001';
    const personId = 'person-001';

    final oldFamiliesData = <v1.FamiliesData>[
      v1.FamiliesData(
        id: familyId,
        name: 'Test Family',
        createdAt: createdAt.millisecondsSinceEpoch,
        updatedAt: updatedAt.millisecondsSinceEpoch,
        deletedAt: null,
      ),
    ];

    final oldPeopleData = <v1.PeopleData>[
      v1.PeopleData(
        id: personId,
        familyId: familyId,
        firstName: 'John',
        middleName: 'Michael',
        lastName: 'Doe',
        displayName: 'John Michael Doe',
        gender: 'male',
        birthYear: '1980',
        birthMonth: '5',
        birthDay: '15',
        birthPrecision: 'day',
        birthQualifier: 'exact',
        deathYear: null,
        deathMonth: null,
        deathDay: null,
        deathPrecision: 'year',
        deathQualifier: 'unknown',
        birthPlace: 'Jaipur',
        deathPlace: null,
        biography: 'Migration test person',
        notes: 'Existing v1 data must survive migration.',
        createdAt: createdAt.millisecondsSinceEpoch,
        updatedAt: updatedAt.millisecondsSinceEpoch,
        deletedAt: null,
      ),
    ];

    final oldParentRelationshipsData = <v1.ParentRelationshipsData>[];

    final oldPartnerRelationshipsData = <v1.PartnerRelationshipsData>[];

    final oldRelationshipEventsData = <v1.RelationshipEventsData>[];

    await verifier.testWithDataIntegrity(
      oldVersion: 1,
      newVersion: 2,
      createOld: v1.DatabaseAtV1.new,
      createNew: v2.DatabaseAtV2.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch.insertAll(oldDb.families, oldFamiliesData);

        batch.insertAll(oldDb.people, oldPeopleData);

        batch.insertAll(oldDb.parentRelationships, oldParentRelationshipsData);

        batch.insertAll(
          oldDb.partnerRelationships,
          oldPartnerRelationshipsData,
        );

        batch.insertAll(oldDb.relationshipEvents, oldRelationshipEventsData);
      },
      validateItems: (newDb) async {
        final families = await newDb.select(newDb.families).get();

        expect(families, hasLength(1));

        final family = families.single;

        expect(family.id, familyId);
        expect(family.name, 'Test Family');
        expect(family.createdAt, createdAt.millisecondsSinceEpoch);
        expect(family.updatedAt, updatedAt.millisecondsSinceEpoch);
        expect(family.deletedAt, null);

        final people = await newDb.select(newDb.people).get();

        expect(people, hasLength(1));

        final person = people.single;

        expect(person.id, personId);
        expect(person.familyId, familyId);
        expect(person.firstName, 'John');
        expect(person.middleName, 'Michael');
        expect(person.lastName, 'Doe');
        expect(person.displayName, 'John Michael Doe');
        expect(person.gender, 'male');

        expect(person.birthYear, '1980');
        expect(person.birthMonth, '5');
        expect(person.birthDay, '15');
        expect(person.birthPrecision, 'day');
        expect(person.birthQualifier, 'exact');

        expect(person.deathYear, null);
        expect(person.deathMonth, null);
        expect(person.deathDay, null);
        expect(person.deathPrecision, 'year');
        expect(person.deathQualifier, 'unknown');

        expect(person.birthPlace, 'Jaipur');
        expect(person.deathPlace, null);
        expect(person.biography, 'Migration test person');
        expect(person.notes, 'Existing v1 data must survive migration.');

        expect(person.createdAt, createdAt.millisecondsSinceEpoch);
        expect(person.updatedAt, updatedAt.millisecondsSinceEpoch);
        expect(person.deletedAt, null);

        expect(await newDb.select(newDb.parentRelationships).get(), isEmpty);

        expect(await newDb.select(newDb.partnerRelationships).get(), isEmpty);

        expect(await newDb.select(newDb.relationshipEvents).get(), isEmpty);
      },
    );
  });
}
