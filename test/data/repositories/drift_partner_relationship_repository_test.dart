import 'package:flutter_test/flutter_test.dart';

import 'package:famility/data/database/app_database.dart' as db;
import 'package:famility/data/repositories/drift_partner_relationship_repository.dart';
import 'package:famility/domain/entities/partner_relationship.dart'
    as domain;
import 'package:famility/domain/enums/confidence.dart';
import 'package:famility/domain/enums/partner_relationship_type.dart';

import '../database/test_database.dart';

void main() {
  late db.AppDatabase database;
  late DriftPartnerRelationshipRepository repository;

  setUp(() {
    database = createTestDatabase();
    repository = DriftPartnerRelationshipRepository(database);
  });

  tearDown(() async {
    await database.close();
  });

  test('saves and retrieves a partner relationship', () async {
    final now = DateTime(2026, 9, 10);

    final relationship = domain.PartnerRelationship(
      id: 'partner-rel-1',
      familyId: 'family-1',
      personAId: 'person-1',
      personBId: 'person-2',
      type: PartnerRelationshipType.marriage,
      confidence: Confidence.confirmed,
      createdAt: now,
      updatedAt: now,
    );

    await repository.save(relationship);

    final result =
        await repository.getById('partner-rel-1');

    expect(result, relationship);
    expect(result?.personAId, 'person-1');
    expect(result?.personBId, 'person-2');
    expect(
      result?.type,
      PartnerRelationshipType.marriage,
    );
  });

  test('retrieves relationships by family', () async {
    final now = DateTime(2026, 9, 10);

    final relationship1 = domain.PartnerRelationship(
      id: 'partner-rel-2',
      familyId: 'family-2',
      personAId: 'person-1',
      personBId: 'person-2',
      type: PartnerRelationshipType.marriage,
      confidence: Confidence.confirmed,
      createdAt: now,
      updatedAt: now,
    );

    final relationship2 = domain.PartnerRelationship(
      id: 'partner-rel-3',
      familyId: 'family-2',
      personAId: 'person-3',
      personBId: 'person-4',
      type: PartnerRelationshipType.partnership,
      confidence: Confidence.probable,
      createdAt: now,
      updatedAt: now,
    );

    final relationship3 = domain.PartnerRelationship(
      id: 'partner-rel-4',
      familyId: 'family-3',
      personAId: 'person-5',
      personBId: 'person-6',
      type: PartnerRelationshipType.partnership,
      confidence: Confidence.confirmed,
      createdAt: now,
      updatedAt: now,
    );

    await repository.save(relationship1);
    await repository.save(relationship2);
    await repository.save(relationship3);

    final results =
        await repository.getByFamilyId('family-2');

    expect(results.length, 2);

    expect(
      results.map((item) => item.id),
      containsAll(<String>[
        'partner-rel-2',
        'partner-rel-3',
      ]),
    );
  });

  test('retrieves relationships involving a person', () async {
    final now = DateTime(2026, 9, 10);

    final relationship1 = domain.PartnerRelationship(
      id: 'partner-rel-5',
      familyId: 'family-4',
      personAId: 'person-10',
      personBId: 'person-11',
      type: PartnerRelationshipType.marriage,
      confidence: Confidence.confirmed,
      createdAt: now,
      updatedAt: now,
    );

    final relationship2 = domain.PartnerRelationship(
      id: 'partner-rel-6',
      familyId: 'family-4',
      personAId: 'person-12',
      personBId: 'person-10',
      type: PartnerRelationshipType.partnership,
      confidence: Confidence.confirmed,
      createdAt: now,
      updatedAt: now,
    );

    final unrelated = domain.PartnerRelationship(
      id: 'partner-rel-7',
      familyId: 'family-4',
      personAId: 'person-20',
      personBId: 'person-21',
      type: PartnerRelationshipType.marriage,
      confidence: Confidence.confirmed,
      createdAt: now,
      updatedAt: now,
    );

    await repository.save(relationship1);
    await repository.save(relationship2);
    await repository.save(unrelated);

    final results =
        await repository.getForPerson('person-10');

    expect(results.length, 2);

    expect(
      results.map((item) => item.id),
      containsAll(<String>[
        'partner-rel-5',
        'partner-rel-6',
      ]),
    );
  });

  test('hides soft-deleted relationships by default', () async {
    final now = DateTime(2026, 9, 10);

    final relationship = domain.PartnerRelationship(
      id: 'partner-rel-8',
      familyId: 'family-5',
      personAId: 'person-30',
      personBId: 'person-31',
      type: PartnerRelationshipType.marriage,
      confidence: Confidence.confirmed,
      createdAt: now,
      updatedAt: now,
    );

    await repository.save(relationship);
    await repository.softDelete('partner-rel-8');

    expect(
      await repository.getById('partner-rel-8'),
      isNull,
    );

    expect(
      await repository.getById(
        'partner-rel-8',
        includeDeleted: true,
      ),
      isNotNull,
    );

    final active =
        await repository.getByFamilyId('family-5');

    expect(active, isEmpty);

    final all =
        await repository.getByFamilyId(
      'family-5',
      includeDeleted: true,
    );

    expect(all.length, 1);
  });

  test('restores a soft-deleted relationship', () async {
    final now = DateTime(2026, 9, 10);

    final relationship = domain.PartnerRelationship(
      id: 'partner-rel-9',
      familyId: 'family-6',
      personAId: 'person-40',
      personBId: 'person-41',
      type: PartnerRelationshipType.partnership,
      confidence: Confidence.possible,
      createdAt: now,
      updatedAt: now,
    );

    await repository.save(relationship);
    await repository.softDelete('partner-rel-9');

    expect(
      await repository.getById('partner-rel-9'),
      isNull,
    );

    await repository.restore('partner-rel-9');

    final restored =
        await repository.getById('partner-rel-9');

    expect(restored, isNotNull);
    expect(restored!.deletedAt, isNull);
    expect(
      restored.type,
      PartnerRelationshipType.partnership,
    );
  });

  test('updates an existing relationship', () async {
    final now = DateTime(2026, 9, 10);

    final original = domain.PartnerRelationship(
      id: 'partner-rel-10',
      familyId: 'family-7',
      personAId: 'person-50',
      personBId: 'person-51',
      type: PartnerRelationshipType.partnership,
      confidence: Confidence.possible,
      createdAt: now,
      updatedAt: now,
    );

    await repository.save(original);

    final updated = domain.PartnerRelationship(
      id: original.id,
      familyId: original.familyId,
      personAId: original.personAId,
      personBId: original.personBId,
      type: PartnerRelationshipType.marriage,
      confidence: Confidence.confirmed,
      createdAt: original.createdAt,
      updatedAt: now.add(
        const Duration(minutes: 5),
      ),
    );

    await repository.save(updated);

    final result =
        await repository.getById('partner-rel-10');

    expect(
      result?.type,
      PartnerRelationshipType.marriage,
    );
    expect(
      result?.confidence,
      Confidence.confirmed,
    );
    expect(
      result?.updatedAt,
      updated.updatedAt,
    );
  });
}