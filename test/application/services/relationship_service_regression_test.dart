import 'package:flutter_test/flutter_test.dart';

import 'package:famility/application/services/parent_relationship_service.dart';
import 'package:famility/application/services/partner_relationship_service.dart';
import 'package:famility/domain/entities/parent_relationship.dart';
import 'package:famility/domain/entities/partner_relationship.dart';
import 'package:famility/domain/services/relationship_validator.dart';

import 'family_graph_service_test.dart' as fixtures;

class TrackingParentRepository
    extends fixtures.FakeParentRelationshipRepository {
  int deleteCalls = 0;
  int restoreCalls = 0;

  @override
  Future<void> softDelete(String relationshipId) async {
    deleteCalls++;

    final existing = await getById(relationshipId, includeDeleted: true);

    if (existing == null) return;

    await save(
      ParentRelationship(
        id: existing.id,
        familyId: existing.familyId,
        parentId: existing.parentId,
        childId: existing.childId,
        type: existing.type,
        role: existing.role,
        confidence: existing.confidence,
        createdAt: existing.createdAt,
        updatedAt: fixtures.testDate,
        deletedAt: fixtures.testDate,
      ),
    );
  }

  @override
  Future<void> restore(String relationshipId) async {
    restoreCalls++;

    final existing = await getById(relationshipId, includeDeleted: true);

    if (existing == null) return;

    await save(
      ParentRelationship(
        id: existing.id,
        familyId: existing.familyId,
        parentId: existing.parentId,
        childId: existing.childId,
        type: existing.type,
        role: existing.role,
        confidence: existing.confidence,
        createdAt: existing.createdAt,
        updatedAt: fixtures.testDate,
      ),
    );
  }
}

class TrackingPartnerRepository
    extends fixtures.FakePartnerRelationshipRepository {
  int deleteCalls = 0;
  int restoreCalls = 0;

  @override
  Future<void> softDelete(String relationshipId) async {
    deleteCalls++;

    final existing = await getById(relationshipId, includeDeleted: true);

    if (existing == null) return;

    await save(
      PartnerRelationship(
        id: existing.id,
        familyId: existing.familyId,
        personAId: existing.personAId,
        personBId: existing.personBId,
        type: existing.type,
        confidence: existing.confidence,
        createdAt: existing.createdAt,
        updatedAt: fixtures.testDate,
        deletedAt: fixtures.testDate,
      ),
    );
  }

  @override
  Future<void> restore(String relationshipId) async {
    restoreCalls++;

    final existing = await getById(relationshipId, includeDeleted: true);

    if (existing == null) return;

    await save(
      PartnerRelationship(
        id: existing.id,
        familyId: existing.familyId,
        personAId: existing.personAId,
        personBId: existing.personBId,
        type: existing.type,
        confidence: existing.confidence,
        createdAt: existing.createdAt,
        updatedAt: fixtures.testDate,
      ),
    );
  }
}

void main() {
  late fixtures.FakePersonRepository personRepository;
  late TrackingParentRepository parentRepository;
  late TrackingPartnerRepository partnerRepository;

  late ParentRelationshipService parentService;
  late PartnerRelationshipService partnerService;

  setUp(() {
    personRepository = fixtures.FakePersonRepository();
    parentRepository = TrackingParentRepository();
    partnerRepository = TrackingPartnerRepository();

    parentService = ParentRelationshipService(
      parentRepository,
      personRepository,
    );

    partnerService = PartnerRelationshipService(
      partnerRepository,
      personRepository,
      validator: const RelationshipValidator(),
    );

    personRepository.people.addAll([
      fixtures.createPerson(id: 'p1'),
      fixtures.createPerson(id: 'p2'),
    ]);
  });

  group('ParentRelationshipService without history', () {
    test('deletes an active relationship', () async {
      await parentRepository.save(
        fixtures.createParentRelationship(
          id: 'r1',
          parentId: 'p1',
          childId: 'p2',
        ),
      );

      await parentService.deleteRelationship('r1');

      expect(parentRepository.deleteCalls, 1);
      expect(await parentRepository.getById('r1'), isNull);

      final deleted = await parentRepository.getById(
        'r1',
        includeDeleted: true,
      );

      expect(deleted!.isDeleted, isTrue);
    });

    test('restores a deleted relationship', () async {
      await parentRepository.save(
        fixtures.createParentRelationship(
          id: 'r1',
          parentId: 'p1',
          childId: 'p2',
          deletedAt: fixtures.testDate,
        ),
      );

      await parentService.restoreRelationship('r1');

      expect(parentRepository.restoreCalls, 1);

      final restored = await parentRepository.getById('r1');

      expect(restored, isNotNull);
      expect(restored!.isDeleted, isFalse);
    });

    test('does not delete a missing relationship', () async {
      await parentService.deleteRelationship('missing');

      expect(parentRepository.deleteCalls, 0);
    });

    test('does not restore a missing relationship', () async {
      await parentService.restoreRelationship('missing');

      expect(parentRepository.restoreCalls, 0);
    });

    test('does not delete an already deleted relationship', () async {
      await parentRepository.save(
        fixtures.createParentRelationship(
          id: 'r1',
          parentId: 'p1',
          childId: 'p2',
          deletedAt: fixtures.testDate,
        ),
      );

      await parentService.deleteRelationship('r1');

      expect(parentRepository.deleteCalls, 0);
    });

    test('does not restore an active relationship', () async {
      await parentRepository.save(
        fixtures.createParentRelationship(
          id: 'r1',
          parentId: 'p1',
          childId: 'p2',
        ),
      );

      await parentService.restoreRelationship('r1');

      expect(parentRepository.restoreCalls, 0);
    });
  });

  group('PartnerRelationshipService without history', () {
    test('deletes an active relationship', () async {
      await partnerRepository.save(
        fixtures.createPartnerRelationship(
          id: 'r1',
          personAId: 'p1',
          personBId: 'p2',
        ),
      );

      await partnerService.deleteRelationship('r1');

      expect(partnerRepository.deleteCalls, 1);
      expect(await partnerRepository.getById('r1'), isNull);

      final deleted = await partnerRepository.getById(
        'r1',
        includeDeleted: true,
      );

      expect(deleted!.isDeleted, isTrue);
    });

    test('restores a deleted relationship', () async {
      await partnerRepository.save(
        fixtures.createPartnerRelationship(
          id: 'r1',
          personAId: 'p1',
          personBId: 'p2',
          deletedAt: fixtures.testDate,
        ),
      );

      await partnerService.restoreRelationship('r1');

      expect(partnerRepository.restoreCalls, 1);

      final restored = await partnerRepository.getById('r1');

      expect(restored, isNotNull);
      expect(restored!.isDeleted, isFalse);
    });

    test('does not delete a missing relationship', () async {
      await partnerService.deleteRelationship('missing');

      expect(partnerRepository.deleteCalls, 0);
    });

    test('does not restore a missing relationship', () async {
      await partnerService.restoreRelationship('missing');

      expect(partnerRepository.restoreCalls, 0);
    });

    test('does not delete an already deleted relationship', () async {
      await partnerRepository.save(
        fixtures.createPartnerRelationship(
          id: 'r1',
          personAId: 'p1',
          personBId: 'p2',
          deletedAt: fixtures.testDate,
        ),
      );

      await partnerService.deleteRelationship('r1');

      expect(partnerRepository.deleteCalls, 0);
    });

    test('does not restore an active relationship', () async {
      await partnerRepository.save(
        fixtures.createPartnerRelationship(
          id: 'r1',
          personAId: 'p1',
          personBId: 'p2',
        ),
      );

      await partnerService.restoreRelationship('r1');

      expect(partnerRepository.restoreCalls, 0);
    });
  });
}
