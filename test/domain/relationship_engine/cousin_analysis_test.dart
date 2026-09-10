import 'package:flutter_test/flutter_test.dart';

import 'package:famility/domain/entities/family_graph.dart';
import 'package:famility/domain/entities/parent_relationship.dart';
import 'package:famility/domain/entities/person.dart';
import 'package:famility/domain/enums/confidence.dart';
import 'package:famility/domain/enums/gender.dart';
import 'package:famility/domain/enums/parent_relationship_type.dart';
import 'package:famility/domain/enums/parent_role.dart';
import 'package:famility/domain/relationship_engine/cousin_analysis.dart';

void main() {
  group('CousinAnalyzer', () {
    test('finds first cousins', () {
      final graph = buildFirstCousinGraph();
      final analyzer = CousinAnalyzer();

      final ancestor =
          analyzer.findNearestCommonBiologicalAncestor(
        graph: graph,
        personAId: 'cousin-a',
        personBId: 'cousin-b',
      );

      expect(ancestor, isNotNull);
      expect(ancestor!.distanceFromA, 2);
      expect(ancestor.distanceFromB, 2);
      expect(ancestor.cousinDegree, 1);
      expect(ancestor.removal, 0);
    });

    test('finds second cousins', () {
      final graph = buildSecondCousinGraph();
      final analyzer = CousinAnalyzer();

      final ancestor =
          analyzer.findNearestCommonBiologicalAncestor(
        graph: graph,
        personAId: 'person-a',
        personBId: 'person-b',
      );

      expect(ancestor, isNotNull);
      expect(ancestor!.distanceFromA, 3);
      expect(ancestor.distanceFromB, 3);
      expect(ancestor.cousinDegree, 2);
      expect(ancestor.removal, 0);
    });

    test('finds first cousin once removed', () {
      final graph = buildFirstCousinOnceRemovedGraph();
      final analyzer = CousinAnalyzer();

      final ancestor =
          analyzer.findNearestCommonBiologicalAncestor(
        graph: graph,
        personAId: 'cousin',
        personBId: 'removed',
      );

      expect(ancestor, isNotNull);
      expect(ancestor!.distanceFromA, 2);
      expect(ancestor.distanceFromB, 3);
      expect(ancestor.cousinDegree, 1);
      expect(ancestor.removal, 1);
    });

    test('ignores adoptive parents when finding biological cousins', () {
      final graph = buildAdoptiveOnlyGraph();
      final analyzer = CousinAnalyzer();

      final ancestor =
          analyzer.findNearestCommonBiologicalAncestor(
        graph: graph,
        personAId: 'person-a',
        personBId: 'person-b',
      );

      expect(ancestor, isNull);
    });

    test('returns null for unrelated people', () {
      final graph = buildUnrelatedGraph();
      final analyzer = CousinAnalyzer();

      final ancestor =
          analyzer.findNearestCommonBiologicalAncestor(
        graph: graph,
        personAId: 'person-a',
        personBId: 'person-b',
      );

      expect(ancestor, isNull);
    });

    test('returns null for same person', () {
      final graph = buildFirstCousinGraph();
      final analyzer = CousinAnalyzer();

      final ancestor =
          analyzer.findNearestCommonBiologicalAncestor(
        graph: graph,
        personAId: 'cousin-a',
        personBId: 'cousin-a',
      );

      expect(ancestor, isNull);
    });
  });
}

FamilyGraph buildFirstCousinGraph() {
  final now = DateTime(2026, 1, 1);

  final people = [
    person('grandparent', now),
    person('parent-a', now),
    person('parent-b', now),
    person('cousin-a', now),
    person('cousin-b', now),
  ];

  final relationships = [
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
  ];

  return FamilyGraph(
    familyId: 'family',
    people: people,
    parentRelationships: relationships,
    partnerRelationships: const [],
  );
}

FamilyGraph buildSecondCousinGraph() {
  final now = DateTime(2026, 1, 1);

  final people = [
    person('ancestor', now),
    person('parent-a1', now),
    person('parent-b1', now),
    person('parent-a2', now),
    person('parent-b2', now),
    person('person-a', now),
    person('person-b', now),
  ];

  final relationships = [
    parentRelationship(
      id: 'r1',
      parentId: 'ancestor',
      childId: 'parent-a1',
      now: now,
    ),
    parentRelationship(
      id: 'r2',
      parentId: 'ancestor',
      childId: 'parent-b1',
      now: now,
    ),
    parentRelationship(
      id: 'r3',
      parentId: 'parent-a1',
      childId: 'parent-a2',
      now: now,
    ),
    parentRelationship(
      id: 'r4',
      parentId: 'parent-b1',
      childId: 'parent-b2',
      now: now,
    ),
    parentRelationship(
      id: 'r5',
      parentId: 'parent-a2',
      childId: 'person-a',
      now: now,
    ),
    parentRelationship(
      id: 'r6',
      parentId: 'parent-b2',
      childId: 'person-b',
      now: now,
    ),
  ];

  return FamilyGraph(
    familyId: 'family',
    people: people,
    parentRelationships: relationships,
    partnerRelationships: const [],
  );
}

FamilyGraph buildFirstCousinOnceRemovedGraph() {
  final now = DateTime(2026, 1, 1);

  final people = [
    person('grandparent', now),
    person('parent-a', now),
    person('parent-b', now),
    person('cousin', now),
    person('cousin-child', now),
    person('removed', now),
  ];

  final relationships = [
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
      childId: 'cousin',
      now: now,
    ),
    parentRelationship(
      id: 'r4',
      parentId: 'parent-b',
      childId: 'cousin-child',
      now: now,
    ),
    parentRelationship(
      id: 'r5',
      parentId: 'cousin-child',
      childId: 'removed',
      now: now,
    ),
  ];

  return FamilyGraph(
    familyId: 'family',
    people: people,
    parentRelationships: relationships,
    partnerRelationships: const [],
  );
}

FamilyGraph buildAdoptiveOnlyGraph() {
  final now = DateTime(2026, 1, 1);

  final people = [
    person('parent', now),
    person('person-a', now),
    person('person-b', now),
  ];

  final relationships = [
    parentRelationship(
      id: 'r1',
      parentId: 'parent',
      childId: 'person-a',
      type: ParentRelationshipType.adoptive,
      now: now,
    ),
    parentRelationship(
      id: 'r2',
      parentId: 'parent',
      childId: 'person-b',
      type: ParentRelationshipType.adoptive,
      now: now,
    ),
  ];

  return FamilyGraph(
    familyId: 'family',
    people: people,
    parentRelationships: relationships,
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
  ParentRelationshipType type =
      ParentRelationshipType.biological,
}) {
  return ParentRelationship(
    id: id,
    familyId: 'family',
    parentId: parentId,
    childId: childId,
    type: type,
    role: ParentRole.unspecified,
    confidence: Confidence.confirmed,
    createdAt: now,
    updatedAt: now,
  );
}