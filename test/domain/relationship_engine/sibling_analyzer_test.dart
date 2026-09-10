import 'package:flutter_test/flutter_test.dart';

import 'package:famility/domain/entities/family_graph.dart';
import 'package:famility/domain/entities/parent_relationship.dart';
import 'package:famility/domain/entities/person.dart';
import 'package:famility/domain/enums/confidence.dart';
import 'package:famility/domain/enums/gender.dart';
import 'package:famility/domain/enums/parent_relationship_type.dart';
import 'package:famility/domain/enums/parent_role.dart';
import 'package:famility/domain/relationship_engine/sibling_analysis.dart';

void main() {
  late SiblingAnalyzer analyzer;

  setUp(() {
    analyzer = SiblingAnalyzer();
  });

  test('identifies full siblings with two shared biological parents', () {
    final graph = buildFullSiblingGraph();

    final result = analyzer.analyze(
      graph: graph,
      personAId: 'child-a',
      personBId: 'child-b',
    );

    expect(result, isNotNull);
    expect(result!.type, SiblingType.full);
    expect(result.isFullSibling, isTrue);
    expect(result.isHalfSibling, isFalse);
    expect(result.sharedParentCount, 2);

    expect(
      result.sharedBiologicalParentIds,
      containsAll(['parent-a', 'parent-b']),
    );
  });

  test('identifies half siblings with one shared biological parent', () {
    final graph = buildHalfSiblingGraph();

    final result = analyzer.analyze(
      graph: graph,
      personAId: 'child-a',
      personBId: 'child-b',
    );

    expect(result, isNotNull);
    expect(result!.type, SiblingType.half);
    expect(result.isHalfSibling, isTrue);
    expect(result.isFullSibling, isFalse);
    expect(result.sharedParentCount, 1);

    expect(
      result.sharedBiologicalParentIds,
      ['shared-parent'],
    );
  });

  test('does not classify adoptive-only siblings as biological siblings', () {
    final graph = buildNonBiologicalSiblingGraph(
      ParentRelationshipType.adoptive,
    );

    final result = analyzer.analyze(
      graph: graph,
      personAId: 'child-a',
      personBId: 'child-b',
    );

    expect(result, isNull);
  });

  test('does not classify step-only siblings as biological siblings', () {
    final graph = buildNonBiologicalSiblingGraph(
      ParentRelationshipType.step,
    );

    final result = analyzer.analyze(
      graph: graph,
      personAId: 'child-a',
      personBId: 'child-b',
    );

    expect(result, isNull);
  });

  test('ignores unknown parent relationship types', () {
    final graph = buildNonBiologicalSiblingGraph(
      ParentRelationshipType.unknown,
    );

    final result = analyzer.analyze(
      graph: graph,
      personAId: 'child-a',
      personBId: 'child-b',
    );

    expect(result, isNull);
  });

  test('returns null when people are unrelated', () {
    final graph = buildUnrelatedGraph();

    final result = analyzer.analyze(
      graph: graph,
      personAId: 'person-a',
      personBId: 'person-b',
    );

    expect(result, isNull);
  });

  test('returns null when comparing a person with themselves', () {
    final graph = buildFullSiblingGraph();

    final result = analyzer.analyze(
      graph: graph,
      personAId: 'child-a',
      personBId: 'child-a',
    );

    expect(result, isNull);
  });

  test('returns null for an unknown person', () {
    final graph = buildFullSiblingGraph();

    final result = analyzer.analyze(
      graph: graph,
      personAId: 'unknown',
      personBId: 'child-a',
    );

    expect(result, isNull);
  });

  test('works regardless of person ordering', () {
    final graph = buildHalfSiblingGraph();

    final result = analyzer.analyze(
      graph: graph,
      personAId: 'child-b',
      personBId: 'child-a',
    );

    expect(result, isNotNull);
    expect(result!.type, SiblingType.half);
    expect(result.sharedBiologicalParentIds, ['shared-parent']);
  });

  test('supports more than two shared biological parents', () {
    final graph = buildThreeParentSiblingGraph();

    final result = analyzer.analyze(
      graph: graph,
      personAId: 'child-a',
      personBId: 'child-b',
    );

    expect(result, isNotNull);
    expect(result!.type, SiblingType.full);
    expect(result.sharedParentCount, 3);
  });
}

FamilyGraph buildFullSiblingGraph() {
  final now = DateTime(2026, 1, 1);

  final people = [
    person('parent-a', now),
    person('parent-b', now),
    person('child-a', now),
    person('child-b', now),
  ];

  final relationships = [
    parentRelationship(
      id: 'relationship-1',
      parentId: 'parent-a',
      childId: 'child-a',
      now: now,
    ),
    parentRelationship(
      id: 'relationship-2',
      parentId: 'parent-b',
      childId: 'child-a',
      now: now,
    ),
    parentRelationship(
      id: 'relationship-3',
      parentId: 'parent-a',
      childId: 'child-b',
      now: now,
    ),
    parentRelationship(
      id: 'relationship-4',
      parentId: 'parent-b',
      childId: 'child-b',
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

FamilyGraph buildHalfSiblingGraph() {
  final now = DateTime(2026, 1, 1);

  final people = [
    person('shared-parent', now),
    person('other-parent-a', now),
    person('other-parent-b', now),
    person('child-a', now),
    person('child-b', now),
  ];

  final relationships = [
    parentRelationship(
      id: 'relationship-1',
      parentId: 'shared-parent',
      childId: 'child-a',
      now: now,
    ),
    parentRelationship(
      id: 'relationship-2',
      parentId: 'other-parent-a',
      childId: 'child-a',
      now: now,
    ),
    parentRelationship(
      id: 'relationship-3',
      parentId: 'shared-parent',
      childId: 'child-b',
      now: now,
    ),
    parentRelationship(
      id: 'relationship-4',
      parentId: 'other-parent-b',
      childId: 'child-b',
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

FamilyGraph buildNonBiologicalSiblingGraph(
  ParentRelationshipType type,
) {
  final now = DateTime(2026, 1, 1);

  final people = [
    person('parent', now),
    person('child-a', now),
    person('child-b', now),
  ];

  final relationships = [
    parentRelationship(
      id: 'relationship-1',
      parentId: 'parent',
      childId: 'child-a',
      type: type,
      now: now,
    ),
    parentRelationship(
      id: 'relationship-2',
      parentId: 'parent',
      childId: 'child-b',
      type: type,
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

FamilyGraph buildThreeParentSiblingGraph() {
  final now = DateTime(2026, 1, 1);

  final people = [
    person('parent-a', now),
    person('parent-b', now),
    person('parent-c', now),
    person('child-a', now),
    person('child-b', now),
  ];

  final relationships = [
    parentRelationship(
      id: 'relationship-1',
      parentId: 'parent-a',
      childId: 'child-a',
      now: now,
    ),
    parentRelationship(
      id: 'relationship-2',
      parentId: 'parent-b',
      childId: 'child-a',
      now: now,
    ),
    parentRelationship(
      id: 'relationship-3',
      parentId: 'parent-c',
      childId: 'child-a',
      now: now,
    ),
    parentRelationship(
      id: 'relationship-4',
      parentId: 'parent-a',
      childId: 'child-b',
      now: now,
    ),
    parentRelationship(
      id: 'relationship-5',
      parentId: 'parent-b',
      childId: 'child-b',
      now: now,
    ),
    parentRelationship(
      id: 'relationship-6',
      parentId: 'parent-c',
      childId: 'child-b',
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