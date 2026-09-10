import 'package:flutter_test/flutter_test.dart';

import 'package:famility/domain/relationship_engine/relationship_path_step.dart';
import 'package:famility/domain/entities/family_graph.dart';
import 'package:famility/domain/entities/parent_relationship.dart';
import 'package:famility/domain/entities/person.dart';
import 'package:famility/domain/enums/confidence.dart';
import 'package:famility/domain/enums/gender.dart';
import 'package:famility/domain/enums/parent_relationship_type.dart';
import 'package:famility/domain/enums/parent_role.dart';
import 'package:famility/domain/relationship_engine/relationship_category.dart';
import 'package:famility/domain/relationship_engine/relationship_classifier.dart';
import 'package:famility/domain/relationship_engine/relationship_path.dart';
import 'package:famility/domain/relationship_engine/relationship_path_finder.dart';

void main() {
  late RelationshipClassifier classifier;
  late RelationshipPathFinder finder;

  setUp(() {
    classifier = RelationshipClassifier();
    finder = RelationshipPathFinder();
  });

  test('classifies aunt or uncle', () {
    final graph = buildAuntUncleGraph();

    final path = finder.findShortestPath(
      graph: graph,
      startPersonId: 'aunt',
      endPersonId: 'niece',
    );

    expect(path, isNotNull);

    final result = classifier.classify(
      graph: graph,
      path: path!,
    );

    expect(
      result.category,
      RelationshipCategory.auntOrUncle,
    );

    expect(result.name, 'Aunt or uncle');
    expect(result.generationDifference, 1);
  });

  test('classifies niece or nephew in reverse direction', () {
    final graph = buildAuntUncleGraph();

    final path = finder.findShortestPath(
      graph: graph,
      startPersonId: 'niece',
      endPersonId: 'aunt',
    );

    expect(path, isNotNull);

    final result = classifier.classify(
      graph: graph,
      path: path!,
    );

    expect(
      result.category,
      RelationshipCategory.nieceOrNephew,
    );

    expect(result.name, 'Niece or nephew');
    expect(result.generationDifference, -1);
  });

  test('classifies first cousins', () {
    final graph = buildFirstCousinGraph();

    final path = finder.findShortestPath(
      graph: graph,
      startPersonId: 'cousin-a',
      endPersonId: 'cousin-b',
    );

    expect(path, isNotNull);

    final result = classifier.classify(
      graph: graph,
      path: path!,
    );

    expect(result.category, RelationshipCategory.cousin);
    expect(result.name, '1st cousin');
    expect(result.cousinDegree, 1);
    expect(result.removal, 0);
    expect(result.generationDifference, 0);
  });

  test('classifies second cousins', () {
    final graph = buildSecondCousinGraph();

    final path = finder.findShortestPath(
      graph: graph,
      startPersonId: 'person-a',
      endPersonId: 'person-b',
    );

    expect(path, isNotNull);

    final result = classifier.classify(
      graph: graph,
      path: path!,
    );

    expect(result.category, RelationshipCategory.cousin);
    expect(result.name, '2nd cousin');
    expect(result.cousinDegree, 2);
    expect(result.removal, 0);
    expect(result.generationDifference, 0);
  });

  test('classifies first cousin once removed', () {
    final graph = buildFirstCousinOnceRemovedGraph();

    final path = finder.findShortestPath(
      graph: graph,
      startPersonId: 'cousin',
      endPersonId: 'removed',
    );

    expect(path, isNotNull);

    final result = classifier.classify(
      graph: graph,
      path: path!,
    );

    expect(result.category, RelationshipCategory.cousin);
    expect(result.name, '1st cousin once removed');
    expect(result.cousinDegree, 1);
    expect(result.removal, 1);
    expect(result.generationDifference, -1);
  });

  test('classifies first cousin once removed in reverse direction', () {
    final graph = buildFirstCousinOnceRemovedGraph();

    final path = finder.findShortestPath(
      graph: graph,
      startPersonId: 'removed',
      endPersonId: 'cousin',
    );

    expect(path, isNotNull);

    final result = classifier.classify(
      graph: graph,
      path: path!,
    );

    expect(result.category, RelationshipCategory.cousin);
    expect(result.name, '1st cousin once removed');
    expect(result.cousinDegree, 1);
    expect(result.removal, 1);
    expect(result.generationDifference, 1);
  });

  test('does not classify adoptive-only relationship as cousin', () {
    final graph = buildAdoptiveOnlyGraph();

    final path = RelationshipPath(
      startPersonId: 'person-a',
      endPersonId: 'person-b',
      steps: [
        const RelationshipPathStep(
          fromPersonId: 'person-a',
          toPersonId: 'parent',
          type: RelationshipPathStepType.parent,
          parentRelationshipType:
              ParentRelationshipType.adoptive,
        ),
        const RelationshipPathStep(
          fromPersonId: 'parent',
          toPersonId: 'person-b',
          type: RelationshipPathStepType.child,
          parentRelationshipType:
              ParentRelationshipType.adoptive,
        ),
      ],
    );

    final result = classifier.classify(
      graph: graph,
      path: path,
    );

    expect(result.category, RelationshipCategory.complex);
  });
}

FamilyGraph buildAuntUncleGraph() {
  final now = DateTime(2026, 1, 1);

  final people = [
    person('grandparent', now),
    person('parent', now),
    person('aunt', now),
    person('niece', now),
  ];

  final relationships = [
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
  ];

  return FamilyGraph(
    familyId: 'family',
    people: people,
    parentRelationships: relationships,
    partnerRelationships: const [],
  );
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