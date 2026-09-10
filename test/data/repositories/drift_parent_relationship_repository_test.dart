import 'package:flutter_test/flutter_test.dart';

import 'package:famility/data/database/app_database.dart' as db;
import 'package:famility/data/repositories/drift_parent_relationship_repository.dart';
import 'package:famility/domain/entities/parent_relationship.dart'
    as domain;
import 'package:famility/domain/enums/confidence.dart';
import 'package:famility/domain/enums/parent_relationship_type.dart';
import 'package:famility/domain/enums/parent_role.dart';

import '../database/test_database.dart';

void main() {
  late db.AppDatabase database;
  late DriftParentRelationshipRepository repository;

  setUp(() {
    database = createTestDatabase();
    repository = DriftParentRelationshipRepository(database);
  });

  tearDown(() async {
    await database.close();
  });

  test('saves and retrieves a parent relationship', () async {
    final now = DateTime(2026, 9, 10);

    final relationship = domain.ParentRelationship(
      id: 'parent-rel-1',
      familyId: 'family-1',
      parentId: 'parent-1',
      childId: 'child-1',
      type: ParentRelationshipType.biological,
      role: ParentRole.father,
      confidence: Confidence.confirmed,
      createdAt: now,
      updatedAt: now,
    );

    await repository.save(relationship);

    final result = await repository.getById('parent-rel-1');

    expect(result, relationship);
    expect(result?.parentId, 'parent-1');
    expect(result?.childId, 'child-1');
    expect(
      result?.type,
      ParentRelationshipType.biological,
    );
    expect(result?.role, ParentRole.father);
  });

  test('retrieves relationships by family', () async {
    final now = DateTime(2026, 9, 10);

    final relationship1 = domain.ParentRelationship(
      id: 'parent-rel-2',
      familyId: 'family-2',
      parentId: 'parent-1',
      childId: 'child-1',
      type: ParentRelationshipType.biological,
      role: ParentRole.mother,
      confidence: Confidence.confirmed,
      createdAt: now,
      updatedAt: now,
    );

    final relationship2 = domain.ParentRelationship(
      id: 'parent-rel-3',
      familyId: 'family-2',
      parentId: 'parent-2',
      childId: 'child-1',
      type: ParentRelationshipType.biological,
      role: ParentRole.father,
      confidence: Confidence.probable,
      createdAt: now,
      updatedAt: now,
    );

    final relationship3 = domain.ParentRelationship(
      id: 'parent-rel-4',
      familyId: 'family-3',
      parentId: 'parent-3',
      childId: 'child-2',
      type: ParentRelationshipType.adoptive,
      role: ParentRole.unspecified,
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
        'parent-rel-2',
        'parent-rel-3',
      ]),
    );
  });

  test('retrieves relationships involving a person', () async {
    final now = DateTime(2026, 9, 10);

    final parentRelationship = domain.ParentRelationship(
      id: 'parent-rel-5',
      familyId: 'family-4',
      parentId: 'parent-10',
      childId: 'child-10',
      type: ParentRelationshipType.biological,
      role: ParentRole.father,
      confidence: Confidence.confirmed,
      createdAt: now,
      updatedAt: now,
    );

    final otherRelationship = domain.ParentRelationship(
      id: 'parent-rel-6',
      familyId: 'family-4',
      parentId: 'parent-20',
      childId: 'child-20',
      type: ParentRelationshipType.adoptive,
      role: ParentRole.unspecified,
      confidence: Confidence.confirmed,
      createdAt: now,
      updatedAt: now,
    );

    await repository.save(parentRelationship);
    await repository.save(otherRelationship);

    final asParent =
        await repository.getForPerson('parent-10');

    expect(asParent.length, 1);
    expect(asParent.first.id, 'parent-rel-5');

    final asChild =
        await repository.getForPerson('child-10');

    expect(asChild.length, 1);
    expect(asChild.first.id, 'parent-rel-5');
  });

  test('hides soft-deleted relationships by default', () async {
    final now = DateTime(2026, 9, 10);

    final relationship = domain.ParentRelationship(
      id: 'parent-rel-7',
      familyId: 'family-5',
      parentId: 'parent-30',
      childId: 'child-30',
      type: ParentRelationshipType.biological,
      role: ParentRole.unspecified,
      confidence: Confidence.confirmed,
      createdAt: now,
      updatedAt: now,
    );

    await repository.save(relationship);
    await repository.softDelete('parent-rel-7');

    expect(
      await repository.getById('parent-rel-7'),
      isNull,
    );

    expect(
      await repository.getById(
        'parent-rel-7',
        includeDeleted: true,
      ),
      isNotNull,
    );

    final active =
        await repository.getByFamilyId('family-5');

    expect(active, isEmpty);

    final all = await repository.getByFamilyId(
      'family-5',
      includeDeleted: true,
    );

    expect(all.length, 1);
  });

  test('restores a soft-deleted relationship', () async {
    final now = DateTime(2026, 9, 10);

    final relationship = domain.ParentRelationship(
      id: 'parent-rel-8',
      familyId: 'family-6',
      parentId: 'parent-40',
      childId: 'child-40',
      type: ParentRelationshipType.step,
      role: ParentRole.unspecified,
      confidence: Confidence.possible,
      createdAt: now,
      updatedAt: now,
    );

    await repository.save(relationship);
    await repository.softDelete('parent-rel-8');

    expect(
      await repository.getById('parent-rel-8'),
      isNull,
    );

    await repository.restore('parent-rel-8');

    final restored =
        await repository.getById('parent-rel-8');

    expect(restored, isNotNull);
    expect(restored!.deletedAt, isNull);
    expect(
      restored.type,
      ParentRelationshipType.step,
    );
  });

  test('updates an existing relationship', () async {
    final now = DateTime(2026, 9, 10);

    final original = domain.ParentRelationship(
      id: 'parent-rel-9',
      familyId: 'family-7',
      parentId: 'parent-50',
      childId: 'child-50',
      type: ParentRelationshipType.biological,
      role: ParentRole.unspecified,
      confidence: Confidence.possible,
      createdAt: now,
      updatedAt: now,
    );

    await repository.save(original);

    final updated = domain.ParentRelationship(
      id: original.id,
      familyId: original.familyId,
      parentId: original.parentId,
      childId: original.childId,
      type: ParentRelationshipType.adoptive,
      role: original.role,
      confidence: Confidence.confirmed,
      createdAt: original.createdAt,
      updatedAt: now.add(
        const Duration(minutes: 5),
      ),
    );

    await repository.save(updated);

    final result =
        await repository.getById('parent-rel-9');

    expect(
      result?.type,
      ParentRelationshipType.adoptive,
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