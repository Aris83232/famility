import 'package:flutter_test/flutter_test.dart';

import 'package:famility/application/services/family_graph_service.dart';
import 'package:famility/domain/entities/parent_relationship.dart';
import 'package:famility/domain/entities/partner_relationship.dart';
import 'package:famility/domain/entities/person.dart';
import 'package:famility/domain/enums/parent_relationship_type.dart';
import 'package:famility/domain/enums/partner_relationship_type.dart';
import 'package:famility/domain/repositories/person_repository.dart';
import 'package:famility/domain/repositories/parent_relationship_repository.dart';
import 'package:famility/domain/repositories/partner_relationship_repository.dart';

class FakePersonRepository implements PersonRepository {
  final List<Person> people = [];

  String? lastFamilyId;
  bool? lastIncludeDeleted;
  int fetchCount = 0;

  @override
  Future<List<Person>> getByFamilyId(
    String familyId, {
    bool includeDeleted = false,
  }) async {
    lastFamilyId = familyId;
    lastIncludeDeleted = includeDeleted;
    fetchCount++;

    return people
        .where(
          (person) =>
              person.familyId == familyId &&
              (includeDeleted || !person.isDeleted),
        )
        .toList();
  }

  @override
  Future<Person?> getById(
    String personId, {
    bool includeDeleted = false,
  }) async {
    for (final person in people) {
      if (person.id == personId && (includeDeleted || !person.isDeleted)) {
        return person;
      }
    }

    return null;
  }

  @override
  Future<void> save(Person person) async {
    people.removeWhere((item) => item.id == person.id);
    people.add(person);
  }

  @override
  Future<void> softDelete(String personId) async {
    throw UnimplementedError();
  }

  @override
  Future<void> restore(String personId) async {
    throw UnimplementedError();
  }
}

class FakeParentRelationshipRepository implements ParentRelationshipRepository {
  final List<ParentRelationship> relationships = [];

  String? lastFamilyId;
  bool? lastIncludeDeleted;
  int fetchCount = 0;

  @override
  Future<List<ParentRelationship>> getByFamilyId(
    String familyId, {
    bool includeDeleted = false,
  }) async {
    lastFamilyId = familyId;
    lastIncludeDeleted = includeDeleted;
    fetchCount++;

    return relationships
        .where(
          (relationship) =>
              relationship.familyId == familyId &&
              (includeDeleted || !relationship.isDeleted),
        )
        .toList();
  }

  @override
  Future<ParentRelationship?> getById(
    String relationshipId, {
    bool includeDeleted = false,
  }) async {
    for (final relationship in relationships) {
      if (relationship.id == relationshipId &&
          (includeDeleted || !relationship.isDeleted)) {
        return relationship;
      }
    }

    return null;
  }

  @override
  Future<List<ParentRelationship>> getForPerson(
    String personId, {
    bool includeDeleted = false,
  }) async {
    return relationships
        .where(
          (relationship) =>
              (relationship.parentId == personId ||
                  relationship.childId == personId) &&
              (includeDeleted || !relationship.isDeleted),
        )
        .toList();
  }

  @override
  Future<void> save(ParentRelationship relationship) async {
    relationships.removeWhere((item) => item.id == relationship.id);

    relationships.add(relationship);
  }

  @override
  Future<void> softDelete(String relationshipId) async {
    throw UnimplementedError();
  }

  @override
  Future<void> restore(String relationshipId) async {
    throw UnimplementedError();
  }
}

class FakePartnerRelationshipRepository
    implements PartnerRelationshipRepository {
  final List<PartnerRelationship> relationships = [];

  String? lastFamilyId;
  bool? lastIncludeDeleted;
  int fetchCount = 0;

  @override
  Future<List<PartnerRelationship>> getByFamilyId(
    String familyId, {
    bool includeDeleted = false,
  }) async {
    lastFamilyId = familyId;
    lastIncludeDeleted = includeDeleted;
    fetchCount++;

    return relationships
        .where(
          (relationship) =>
              relationship.familyId == familyId &&
              (includeDeleted || !relationship.isDeleted),
        )
        .toList();
  }

  @override
  Future<PartnerRelationship?> getById(
    String relationshipId, {
    bool includeDeleted = false,
  }) async {
    for (final relationship in relationships) {
      if (relationship.id == relationshipId &&
          (includeDeleted || !relationship.isDeleted)) {
        return relationship;
      }
    }

    return null;
  }

  @override
  Future<List<PartnerRelationship>> getForPerson(
    String personId, {
    bool includeDeleted = false,
  }) async {
    return relationships
        .where(
          (relationship) =>
              (relationship.personAId == personId ||
                  relationship.personBId == personId) &&
              (includeDeleted || !relationship.isDeleted),
        )
        .toList();
  }

  @override
  Future<void> save(PartnerRelationship relationship) async {
    relationships.removeWhere((item) => item.id == relationship.id);

    relationships.add(relationship);
  }

  @override
  Future<void> softDelete(String relationshipId) async {
    throw UnimplementedError();
  }

  @override
  Future<void> restore(String relationshipId) async {
    throw UnimplementedError();
  }
}

final testDate = DateTime.utc(2026, 1, 1);

Person createPerson({
  required String id,
  String familyId = 'family-1',
  String? name,
  DateTime? deletedAt,
}) {
  return Person(
    id: id,
    familyId: familyId,
    firstName: name,
    createdAt: testDate,
    updatedAt: testDate,
    deletedAt: deletedAt,
  );
}

ParentRelationship createParentRelationship({
  required String id,
  required String parentId,
  required String childId,
  String familyId = 'family-1',
  ParentRelationshipType type = ParentRelationshipType.biological,
  DateTime? deletedAt,
}) {
  return ParentRelationship(
    id: id,
    familyId: familyId,
    parentId: parentId,
    childId: childId,
    type: type,
    createdAt: testDate,
    updatedAt: testDate,
    deletedAt: deletedAt,
  );
}

PartnerRelationship createPartnerRelationship({
  required String id,
  required String personAId,
  required String personBId,
  String familyId = 'family-1',
  PartnerRelationshipType type = PartnerRelationshipType.marriage,
  DateTime? deletedAt,
}) {
  return PartnerRelationship(
    id: id,
    familyId: familyId,
    personAId: personAId,
    personBId: personBId,
    type: type,
    createdAt: testDate,
    updatedAt: testDate,
    deletedAt: deletedAt,
  );
}

void main() {
  late FakePersonRepository personRepository;
  late FakeParentRelationshipRepository parentRepository;
  late FakePartnerRelationshipRepository partnerRepository;
  late FamilyGraphService service;

  setUp(() {
    personRepository = FakePersonRepository();
    parentRepository = FakeParentRelationshipRepository();
    partnerRepository = FakePartnerRelationshipRepository();

    service = FamilyGraphService(
      personRepository,
      parentRepository,
      partnerRepository,
    );
  });

  group('FamilyGraphService', () {
    test('returns an empty graph for an empty family', () async {
      final graph = await service.getGraph('family-1');

      expect(graph.familyId, 'family-1');
      expect(graph.activePeople, isEmpty);
      expect(graph.parentRelationships, isEmpty);
      expect(graph.partnerRelationships, isEmpty);
    });

    test('loads all active family members', () async {
      personRepository.people.addAll([
        createPerson(id: 'p1', name: 'John'),
        createPerson(id: 'p2', name: 'Alice'),
        createPerson(id: 'p3', name: 'David'),
      ]);

      final graph = await service.getGraph('family-1');

      expect(graph.activePeople, hasLength(3));

      expect(
        graph.activePeople.map((person) => person.id),
        unorderedEquals(['p1', 'p2', 'p3']),
      );
    });

    test('loads parent relationships', () async {
      personRepository.people.addAll([
        createPerson(id: 'parent'),
        createPerson(id: 'child'),
      ]);

      parentRepository.relationships.add(
        createParentRelationship(
          id: 'r1',
          parentId: 'parent',
          childId: 'child',
        ),
      );

      final graph = await service.getGraph('family-1');

      expect(graph.parentRelationships, hasLength(1));
      expect(graph.areParentAndChild('parent', 'child'), isTrue);
      expect(graph.areParentAndChild('child', 'parent'), isFalse);
    });

    test('loads multiple partner relationships', () async {
      personRepository.people.addAll([
        createPerson(id: 'p1'),
        createPerson(id: 'p2'),
        createPerson(id: 'p3'),
      ]);

      partnerRepository.relationships.addAll([
        createPartnerRelationship(id: 'r1', personAId: 'p1', personBId: 'p2'),
        createPartnerRelationship(
          id: 'r2',
          personAId: 'p1',
          personBId: 'p3',
          type: PartnerRelationshipType.divorced,
        ),
      ]);

      final graph = await service.getGraph('family-1');

      expect(graph.partnerRelationships, hasLength(2));

      expect(
        graph.partnerPeopleOf('p1').map((person) => person.id),
        unorderedEquals(['p2', 'p3']),
      );

      expect(
        graph.partnerRelationships.map((relationship) => relationship.type),
        contains(PartnerRelationshipType.divorced),
      );
    });

    test('isolates data belonging to different families', () async {
      personRepository.people.addAll([
        createPerson(id: 'p1'),
        createPerson(id: 'p2'),
        createPerson(id: 'p3', familyId: 'family-2'),
        createPerson(id: 'p4', familyId: 'family-2'),
      ]);

      parentRepository.relationships.addAll([
        createParentRelationship(id: 'r1', parentId: 'p1', childId: 'p2'),
        createParentRelationship(
          id: 'r2',
          parentId: 'p3',
          childId: 'p4',
          familyId: 'family-2',
        ),
      ]);

      partnerRepository.relationships.add(
        createPartnerRelationship(
          id: 'r3',
          personAId: 'p3',
          personBId: 'p4',
          familyId: 'family-2',
        ),
      );

      final graph = await service.getGraph('family-1');

      expect(
        graph.activePeople.map((person) => person.id),
        unorderedEquals(['p1', 'p2']),
      );

      expect(graph.parentRelationships, hasLength(1));
      expect(graph.partnerRelationships, isEmpty);
      expect(graph.containsPerson('p3'), isFalse);
    });

    test('excludes deleted people', () async {
      personRepository.people.addAll([
        createPerson(id: 'active'),
        createPerson(id: 'deleted', deletedAt: testDate),
      ]);

      final graph = await service.getGraph('family-1');

      expect(graph.people, hasLength(1));
      expect(graph.containsPerson('active'), isTrue);
      expect(graph.containsPerson('deleted'), isFalse);
    });

    test('excludes deleted relationships', () async {
      personRepository.people.addAll([
        createPerson(id: 'p1'),
        createPerson(id: 'p2'),
      ]);

      parentRepository.relationships.add(
        createParentRelationship(
          id: 'r1',
          parentId: 'p1',
          childId: 'p2',
          deletedAt: testDate,
        ),
      );

      partnerRepository.relationships.add(
        createPartnerRelationship(
          id: 'r2',
          personAId: 'p1',
          personBId: 'p2',
          deletedAt: testDate,
        ),
      );

      final graph = await service.getGraph('family-1');

      expect(graph.parentRelationships, isEmpty);
      expect(graph.partnerRelationships, isEmpty);
    });

    test('ignores dangling relationships in graph lookups', () async {
      personRepository.people.add(createPerson(id: 'p1'));

      parentRepository.relationships.add(
        createParentRelationship(id: 'r1', parentId: 'missing', childId: 'p1'),
      );

      partnerRepository.relationships.add(
        createPartnerRelationship(
          id: 'r2',
          personAId: 'p1',
          personBId: 'missing',
        ),
      );

      final graph = await service.getGraph('family-1');

      expect(graph.parentsOf('p1'), isEmpty);
      expect(graph.partnersOf('p1'), isEmpty);
    });

    test('preserves unknown-person placeholders', () async {
      personRepository.people.add(createPerson(id: 'unknown'));

      final graph = await service.getGraph('family-1');

      expect(graph.activePeople, hasLength(1));
      expect(graph.personById('unknown')!.isUnknownPerson, isTrue);
      expect(graph.personById('unknown')!.name, 'Unknown person');
    });

    test('queries each repository once for the requested family', () async {
      await service.getGraph('family-123');

      expect(personRepository.fetchCount, 1);
      expect(parentRepository.fetchCount, 1);
      expect(partnerRepository.fetchCount, 1);

      expect(personRepository.lastFamilyId, 'family-123');
      expect(parentRepository.lastFamilyId, 'family-123');
      expect(partnerRepository.lastFamilyId, 'family-123');

      expect(personRepository.lastIncludeDeleted, isFalse);
      expect(parentRepository.lastIncludeDeleted, isFalse);
      expect(partnerRepository.lastIncludeDeleted, isFalse);
    });

    test('reloads data on subsequent requests', () async {
      final firstGraph = await service.getGraph('family-1');

      personRepository.people.add(createPerson(id: 'new-person'));

      final secondGraph = await service.getGraph('family-1');

      expect(firstGraph.activePeople, isEmpty);
      expect(secondGraph.activePeople, hasLength(1));
      expect(secondGraph.containsPerson('new-person'), isTrue);
      expect(personRepository.fetchCount, 2);
    });
  });
}
