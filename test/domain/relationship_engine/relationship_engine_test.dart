import 'package:flutter_test/flutter_test.dart';

import 'package:famility/domain/entities/family_graph.dart';
import 'package:famility/domain/entities/parent_relationship.dart';
import 'package:famility/domain/entities/person.dart';
import 'package:famility/domain/entities/partner_relationship.dart';
import 'package:famility/domain/enums/confidence.dart';
import 'package:famility/domain/enums/gender.dart';
import 'package:famility/domain/enums/parent_relationship_type.dart';
import 'package:famility/domain/enums/parent_role.dart';
import 'package:famility/domain/enums/partner_relationship_type.dart';
import 'package:famility/domain/relationship_engine/relationship_engine.dart';
import 'package:famility/domain/relationship_engine/relationship_result.dart';

void main() {
  late RelationshipEngine engine;

  setUp(() {
    engine = RelationshipEngine();
  });

  group('RelationshipEngine', () {
    test('finds direct parent relationship', () {
      final graph = buildParentGraph();

      final result = engine.findRelationship(
        graph: graph,
        personAId: 'child',
        personBId: 'parent',
      );

      expect(result.type, RelationshipResultType.direct);
      expect(result.relationshipName, 'Parent');
      expect(result.hasPath, isTrue);
      expect(result.pathCount, 1);
    });

    test('finds direct child relationship', () {
      final graph = buildParentGraph();

      final result = engine.findRelationship(
        graph: graph,
        personAId: 'parent',
        personBId: 'child',
      );

      expect(result.type, RelationshipResultType.direct);
      expect(result.relationshipName, 'Child');
      expect(result.hasPath, isTrue);
    });

    test('finds spouse relationship', () {
      final graph = buildSpouseGraph();

      final result = engine.findRelationship(
        graph: graph,
        personAId: 'person-a',
        personBId: 'person-b',
      );

      expect(
        result.type,
        RelationshipResultType.direct,
      );

      expect(
        result.relationshipName,
        'Spouse or partner',
      );
    });

    test('finds sibling relationship', () {
      final graph = buildSiblingGraph();

      final result = engine.findRelationship(
        graph: graph,
        personAId: 'child-a',
        personBId: 'child-b',
      );

      expect(
        result.type,
        RelationshipResultType.conventional,
      );

      expect(result.relationshipName, 'Sibling');
      expect(result.hasPath, isTrue);
    });

    test('finds half-sibling relationship', () {
      final graph = buildHalfSiblingGraph();

      final result = engine.findRelationship(
        graph: graph,
        personAId: 'child-a',
        personBId: 'child-b',
      );

      expect(
        result.type,
        RelationshipResultType.conventional,
      );

      expect(result.relationshipName, 'Half-sibling');
    });

    test('finds grandparent relationship', () {
      final graph = buildGenerationGraph(2);

      final result = engine.findRelationship(
        graph: graph,
        personAId: 'person-0',
        personBId: 'person-2',
      );

      expect(
        result.type,
        RelationshipResultType.conventional,
      );

      expect(result.relationshipName, 'Grandparent');
    });

    test('finds first cousin relationship', () {
      final graph = buildFirstCousinGraph();

      final result = engine.findRelationship(
        graph: graph,
        personAId: 'cousin-a',
        personBId: 'cousin-b',
      );

      expect(
        result.type,
        RelationshipResultType.conventional,
      );

      expect(result.relationshipName, '1st cousin');
    });

    test('finds aunt or uncle relationship', () {
      final graph = buildAuntGraph();

      final result = engine.findRelationship(
        graph: graph,
        personAId: 'aunt',
        personBId: 'niece',
      );

      expect(
        result.type,
        RelationshipResultType.conventional,
      );

      expect(result.relationshipName, 'Aunt or uncle');
    });

    test('returns Self for the same person', () {
      final graph = buildParentGraph();

      final result = engine.findRelationship(
        graph: graph,
        personAId: 'child',
        personBId: 'child',
      );

      expect(
        result.type,
        RelationshipResultType.direct,
      );

      expect(result.relationshipName, 'Self');
      expect(result.primaryPath!.isEmpty, isTrue);
      expect(result.pathCount, 1);
    });

    test('returns unrelated for disconnected people', () {
      final graph = buildUnrelatedGraph();

      final result = engine.findRelationship(
        graph: graph,
        personAId: 'person-a',
        personBId: 'person-b',
      );

      expect(
        result.type,
        RelationshipResultType.unrelated,
      );

      expect(result.relationshipName, isNull);
      expect(result.hasPath, isFalse);
      expect(result.pathCount, 0);
    });

    test('returns unrelated for unknown person', () {
      final graph = buildParentGraph();

      final result = engine.findRelationship(
        graph: graph,
        personAId: 'child',
        personBId: 'does-not-exist',
      );

      expect(
        result.type,
        RelationshipResultType.unrelated,
      );

      expect(result.hasPath, isFalse);
    });

    test('preserves primary path', () {
      final graph = buildParentGraph();

      final result = engine.findRelationship(
        graph: graph,
        personAId: 'child',
        personBId: 'parent',
      );

      expect(result.primaryPath, isNotNull);
      expect(
        result.primaryPath!.startPersonId,
        'child',
      );

      expect(
        result.primaryPath!.endPersonId,
        'parent',
      );

      expect(result.primaryPath!.length, 1);
    });

    test('respects maxPaths', () {
      final graph = buildMultiplePathGraph();

      final result = engine.findRelationship(
        graph: graph,
        personAId: 'child-a',
        personBId: 'child-b',
        maxPaths: 1,
      );

      expect(result.pathCount, 1);
    });
  });
}

FamilyGraph buildParentGraph() {
  final now = DateTime(2026, 1, 1);

  return FamilyGraph(
    familyId: 'family',
    people: [
      person('parent', now),
      person('child', now),
    ],
    parentRelationships: [
      parentRelationship(
        id: 'parent-child',
        parentId: 'parent',
        childId: 'child',
        now: now,
      ),
    ],
    partnerRelationships: const [],
  );
}

FamilyGraph buildSpouseGraph() {
  final now = DateTime(2026, 1, 1);

  return FamilyGraph(
    familyId: 'family',
    people: [
      person('person-a', now),
      person('person-b', now),
    ],
    parentRelationships: const [],
    partnerRelationships: [
      PartnerRelationship(
        id: 'partner',
        familyId: 'family',
        personAId: 'person-a',
        personBId: 'person-b',
        type: PartnerRelationshipType.marriage,
        confidence: Confidence.confirmed,
        createdAt: now,
        updatedAt: now,
      ),
    ],
  );
}

FamilyGraph buildSiblingGraph() {
  final now = DateTime(2026, 1, 1);

  return FamilyGraph(
    familyId: 'family',
    people: [
      person('parent-a', now),
      person('parent-b', now),
      person('child-a', now),
      person('child-b', now),
    ],
    parentRelationships: [
      parentRelationship(
        id: 'r1',
        parentId: 'parent-a',
        childId: 'child-a',
        now: now,
      ),
      parentRelationship(
        id: 'r2',
        parentId: 'parent-b',
        childId: 'child-a',
        now: now,
      ),
      parentRelationship(
        id: 'r3',
        parentId: 'parent-a',
        childId: 'child-b',
        now: now,
      ),
      parentRelationship(
        id: 'r4',
        parentId: 'parent-b',
        childId: 'child-b',
        now: now,
      ),
    ],
    partnerRelationships: const [],
  );
}

FamilyGraph buildHalfSiblingGraph() {
  final now = DateTime(2026, 1, 1);

  return FamilyGraph(
    familyId: 'family',
    people: [
      person('shared-parent', now),
      person('other-parent-a', now),
      person('other-parent-b', now),
      person('child-a', now),
      person('child-b', now),
    ],
    parentRelationships: [
      parentRelationship(
        id: 'r1',
        parentId: 'shared-parent',
        childId: 'child-a',
        now: now,
      ),
      parentRelationship(
        id: 'r2',
        parentId: 'other-parent-a',
        childId: 'child-a',
        now: now,
      ),
      parentRelationship(
        id: 'r3',
        parentId: 'shared-parent',
        childId: 'child-b',
        now: now,
      ),
      parentRelationship(
        id: 'r4',
        parentId: 'other-parent-b',
        childId: 'child-b',
        now: now,
      ),
    ],
    partnerRelationships: const [],
  );
}

FamilyGraph buildGenerationGraph(int generations) {
  final now = DateTime(2026, 1, 1);

  final people = List.generate(
    generations + 1,
    (index) => person(
      'person-$index',
      now,
    ),
  );

  final relationships = List.generate(
    generations,
    (index) => parentRelationship(
      id: 'relationship-$index',
      parentId: 'person-${index + 1}',
      childId: 'person-$index',
      now: now,
    ),
  );

  return FamilyGraph(
    familyId: 'family',
    people: people,
    parentRelationships: relationships,
    partnerRelationships: const [],
  );
}

FamilyGraph buildFirstCousinGraph() {
  final now = DateTime(2026, 1, 1);

  return FamilyGraph(
    familyId: 'family',
    people: [
      person('grandparent', now),
      person('parent-a', now),
      person('parent-b', now),
      person('cousin-a', now),
      person('cousin-b', now),
    ],
    parentRelationships: [
      parentRelationship(
        id: 'r1',
        parentId: 'grandparent',
        childId: 'parent-a',
        now: now,
      ),
      parentRelationship(
        id: 'r2',
        parentId: 'grandparent',
        childId: 'parent-b',
        now: now,
      ),
      parentRelationship(
        id: 'r3',
        parentId: 'parent-a',
        childId: 'cousin-a',
        now: now,
      ),
      parentRelationship(
        id: 'r4',
        parentId: 'parent-b',
        childId: 'cousin-b',
        now: now,
      ),
    ],
    partnerRelationships: const [],
  );
}

FamilyGraph buildAuntGraph() {
  final now = DateTime(2026, 1, 1);

  return FamilyGraph(
    familyId: 'family',
    people: [
      person('grandparent', now),
      person('parent', now),
      person('aunt', now),
      person('niece', now),
    ],
    parentRelationships: [
      parentRelationship(
        id: 'r1',
        parentId: 'grandparent',
        childId: 'parent',
        now: now,
      ),
      parentRelationship(
        id: 'r2',
        parentId: 'grandparent',
        childId: 'aunt',
        now: now,
      ),
      parentRelationship(
        id: 'r3',
        parentId: 'parent',
        childId: 'niece',
        now: now,
      ),
    ],
    partnerRelationships: const [],
  );
}

FamilyGraph buildMultiplePathGraph() {
  final now = DateTime(2026, 1, 1);

  return FamilyGraph(
    familyId: 'family',
    people: [
      person('parent-a', now),
      person('parent-b', now),
      person('child-a', now),
      person('child-b', now),
    ],
    parentRelationships: [
      parentRelationship(
        id: 'r1',
        parentId: 'parent-a',
        childId: 'child-a',
        now: now,
      ),
      parentRelationship(
        id: 'r2',
        parentId: 'parent-a',
        childId: 'child-b',
        now: now,
      ),
      parentRelationship(
        id: 'r3',
        parentId: 'parent-b',
        childId: 'child-a',
        now: now,
      ),
      parentRelationship(
        id: 'r4',
        parentId: 'parent-b',
        childId: 'child-b',
        now: now,
      ),
    ],
    partnerRelationships: const [],
  );
}

FamilyGraph buildUnrelatedGraph() {
  final now = DateTime(2026, 1, 1);

  return FamilyGraph(
    familyId: 'family',
    people: [
      person('person-a', now),
      person('person-b', now),
    ],
    parentRelationships: const [],
    partnerRelationships: const [],
  );
}

Person person(
  String id,
  DateTime now,
) {
  return Person(
    id: id,
    familyId: 'family',
    firstName: id,
    gender: Gender.unknown,
    createdAt: now,
    updatedAt: now,
  );
}

ParentRelationship parentRelationship({
  required String id,
  required String parentId,
  required String childId,
  required DateTime now,
}) {
  return ParentRelationship(
    id: id,
    familyId: 'family',
    parentId: parentId,
    childId: childId,
    type: ParentRelationshipType.biological,
    role: ParentRole.unspecified,
    confidence: Confidence.confirmed,
    createdAt: now,
    updatedAt: now,
  );
}