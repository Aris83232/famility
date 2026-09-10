import 'package:flutter_test/flutter_test.dart';

import 'package:famility/domain/entities/family_graph.dart';
import 'package:famility/domain/entities/parent_relationship.dart';
import 'package:famility/domain/entities/person.dart';
import 'package:famility/domain/enums/confidence.dart';
import 'package:famility/domain/enums/gender.dart';
import 'package:famility/domain/enums/parent_relationship_type.dart';
import 'package:famility/domain/enums/parent_role.dart';
import 'package:famility/domain/relationship_engine/common_ancestor.dart';
import 'package:famility/domain/relationship_engine/common_ancestor_analyzer.dart';

void main() {
  late CommonAncestorAnalyzer analyzer;

  setUp(() {
    analyzer = CommonAncestorAnalyzer();
  });

  test('finds a direct common parent for siblings', () {
    final graph = buildSiblingGraph();

    final result = analyzer.findCommonAncestors(
      graph: graph,
      personAId: 'child-a',
      personBId: 'child-b',
    );

    expect(
      result,
      [
        const CommonAncestor(
          personId: 'parent',
          distanceFromA: 1,
          distanceFromB: 1,
        ),
      ],
    );
  });

  test('finds a shared grandparent for first cousins', () {
    final graph = buildCousinGraph();

    final result = analyzer.findCommonAncestors(
      graph: graph,
      personAId: 'cousin-a',
      personBId: 'cousin-b',
    );

    expect(result.length, 1);

    expect(
      result.first,
      const CommonAncestor(
        personId: 'grandparent',
        distanceFromA: 2,
        distanceFromB: 2,
      ),
    );
  });

  test('finds multiple common ancestors', () {
    final graph = buildFullSiblingGraph();

    final result = analyzer.findCommonAncestors(
      graph: graph,
      personAId: 'child-a',
      personBId: 'child-b',
    );

    expect(result.length, 2);

    expect(
      result,
      contains(
        const CommonAncestor(
          personId: 'parent-a',
          distanceFromA: 1,
          distanceFromB: 1,
        ),
      ),
    );

    expect(
      result,
      contains(
        const CommonAncestor(
          personId: 'parent-b',
          distanceFromA: 1,
          distanceFromB: 1,
        ),
      ),
    );
  });

  test('finds the nearest common ancestor first', () {
    final graph = buildExtendedGraph();

    final result = analyzer.findCommonAncestors(
      graph: graph,
      personAId: 'person-a',
      personBId: 'person-b',
    );

    expect(result, isNotEmpty);

    expect(result.first.personId, 'parent');
    expect(result.first.distanceFromA, 1);
    expect(result.first.distanceFromB, 1);
  });

  test('returns no ancestors for unrelated people', () {
    final graph = buildUnrelatedGraph();

    final result = analyzer.findCommonAncestors(
      graph: graph,
      personAId: 'person-a',
      personBId: 'person-b',
    );

    expect(result, isEmpty);
  });

  test('returns no ancestors for unknown people', () {
    final graph = buildSiblingGraph();

    final result = analyzer.findCommonAncestors(
      graph: graph,
      personAId: 'does-not-exist',
      personBId: 'child-b',
    );

    expect(result, isEmpty);
  });

  test('returns no ancestors when comparing a person with themselves', () {
    final graph = buildSiblingGraph();

    final result = analyzer.findCommonAncestors(
      graph: graph,
      personAId: 'child-a',
      personBId: 'child-a',
    );

    expect(result, isEmpty);
  });

  test('handles common ancestors across multiple generations', () {
    final graph = buildMultiGenerationBranchGraph();

    final result = analyzer.findCommonAncestors(
      graph: graph,
      personAId: 'person-a',
      personBId: 'person-b',
    );

    expect(result.length, 2);

    expect(
      result.first,
      const CommonAncestor(
        personId: 'grandparent',
        distanceFromA: 2,
        distanceFromB: 2,
      ),
    );

    expect(
      result[1],
      const CommonAncestor(
        personId: 'great-grandparent',
        distanceFromA: 3,
        distanceFromB: 3,
      ),
    );
  });
}

FamilyGraph buildSiblingGraph() {
  final now = DateTime(2026, 1, 1);

  final people = [
    person('parent', now),
    person('child-a', now),
    person('child-b', now),
  ];

  final relationships = [
    parentRelationship(
      id: 'parent-a',
      parentId: 'parent',
      childId: 'child-a',
      now: now,
    ),
    parentRelationship(
      id: 'parent-b',
      parentId: 'parent',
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
      parentId: 'parent-a',
      childId: 'child-b',
      now: now,
    ),
    parentRelationship(
      id: 'relationship-3',
      parentId: 'parent-b',
      childId: 'child-a',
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

FamilyGraph buildCousinGraph() {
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
      id: 'relationship-1',
      parentId: 'grandparent',
      childId: 'parent-a',
      now: now,
    ),
    parentRelationship(
      id: 'relationship-2',
      parentId: 'grandparent',
      childId: 'parent-b',
      now: now,
    ),
    parentRelationship(
      id: 'relationship-3',
      parentId: 'parent-a',
      childId: 'cousin-a',
      now: now,
    ),
    parentRelationship(
      id: 'relationship-4',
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

FamilyGraph buildExtendedGraph() {
  final now = DateTime(2026, 1, 1);

  final people = [
    person('grandparent', now),
    person('parent', now),
    person('person-a', now),
    person('person-b', now),
  ];

  final relationships = [
    parentRelationship(
      id: 'relationship-1',
      parentId: 'grandparent',
      childId: 'parent',
      now: now,
    ),
    parentRelationship(
      id: 'relationship-2',
      parentId: 'parent',
      childId: 'person-a',
      now: now,
    ),
    parentRelationship(
      id: 'relationship-3',
      parentId: 'parent',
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

FamilyGraph buildMultiGenerationBranchGraph() {
  final now = DateTime(2026, 1, 1);

  final people = [
    person('great-grandparent', now),
    person('grandparent', now),
    person('parent-a', now),
    person('parent-b', now),
    person('person-a', now),
    person('person-b', now),
  ];

  final relationships = [
    parentRelationship(
      id: 'relationship-1',
      parentId: 'great-grandparent',
      childId: 'grandparent',
      now: now,
    ),
    parentRelationship(
      id: 'relationship-2',
      parentId: 'grandparent',
      childId: 'parent-a',
      now: now,
    ),
    parentRelationship(
      id: 'relationship-3',
      parentId: 'grandparent',
      childId: 'parent-b',
      now: now,
    ),
    parentRelationship(
      id: 'relationship-4',
      parentId: 'parent-a',
      childId: 'person-a',
      now: now,
    ),
    parentRelationship(
      id: 'relationship-5',
      parentId: 'parent-b',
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