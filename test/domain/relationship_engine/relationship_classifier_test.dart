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
import 'package:famility/domain/relationship_engine/relationship_category.dart';
import 'package:famility/domain/relationship_engine/relationship_classification.dart';
import 'package:famility/domain/relationship_engine/relationship_classifier.dart';
import 'package:famility/domain/relationship_engine/relationship_path.dart';
import 'package:famility/domain/relationship_engine/relationship_path_finder.dart';
import 'package:famility/domain/relationship_engine/relationship_path_step.dart';

void main() {
  late RelationshipClassifier classifier;
  late RelationshipPathFinder finder;

  setUp(() {
    classifier = RelationshipClassifier();
    finder = RelationshipPathFinder();
  });

  group('RelationshipClassifier', () {
    test('classifies the same person as Self', () {
      final graph = buildGraph();

      final path = finder.findShortestPath(
        graph: graph,
        startPersonId: 'child',
        endPersonId: 'child',
      );

      expect(path, isNotNull);

      final result = classifier.classify(
        graph: graph,
        path: path!,
      );

      expect(
        result,
        const RelationshipClassification(
          category: RelationshipCategory.self,
          name: 'Self',
          generationDifference: 0,
        ),
      );
    });

    test('classifies biological parent', () {
      final graph = buildGraph();

      final path = finder.findShortestPath(
        graph: graph,
        startPersonId: 'child',
        endPersonId: 'mother',
      );

      expect(path, isNotNull);

      final result = classifier.classify(
        graph: graph,
        path: path!,
      );

      expect(result.category, RelationshipCategory.parent);
      expect(result.name, 'Parent');
      expect(result.generationDifference, 1);
    });

    test('classifies biological child', () {
      final graph = buildGraph();

      final path = finder.findShortestPath(
        graph: graph,
        startPersonId: 'mother',
        endPersonId: 'child',
      );

      expect(path, isNotNull);

      final result = classifier.classify(
        graph: graph,
        path: path!,
      );

      expect(result.category, RelationshipCategory.child);
      expect(result.name, 'Child');
      expect(result.generationDifference, -1);
    });

    test('classifies adoptive parent', () {
      final graph = buildGraph(
        parentType: ParentRelationshipType.adoptive,
      );

      final path = finder.findShortestPath(
        graph: graph,
        startPersonId: 'child',
        endPersonId: 'mother',
      );

      expect(path, isNotNull);

      final result = classifier.classify(
        graph: graph,
        path: path!,
      );

      expect(result.category, RelationshipCategory.adoptive);
      expect(result.name, 'Adoptive parent');
      expect(result.generationDifference, 1);
    });

    test('classifies adopted child', () {
      final graph = buildGraph(
        parentType: ParentRelationshipType.adoptive,
      );

      final path = finder.findShortestPath(
        graph: graph,
        startPersonId: 'mother',
        endPersonId: 'child',
      );

      expect(path, isNotNull);

      final result = classifier.classify(
        graph: graph,
        path: path!,
      );

      expect(result.category, RelationshipCategory.adoptive);
      expect(result.name, 'Adopted child');
      expect(result.generationDifference, -1);
    });

    test('classifies step-parent', () {
      final graph = buildGraph(
        parentType: ParentRelationshipType.step,
      );

      final path = finder.findShortestPath(
        graph: graph,
        startPersonId: 'child',
        endPersonId: 'mother',
      );

      expect(path, isNotNull);

      final result = classifier.classify(
        graph: graph,
        path: path!,
      );

      expect(result.category, RelationshipCategory.step);
      expect(result.name, 'Step-parent');
      expect(result.generationDifference, 1);
    });

    test('classifies step-child', () {
      final graph = buildGraph(
        parentType: ParentRelationshipType.step,
      );

      final path = finder.findShortestPath(
        graph: graph,
        startPersonId: 'mother',
        endPersonId: 'child',
      );

      expect(path, isNotNull);

      final result = classifier.classify(
        graph: graph,
        path: path!,
      );

      expect(result.category, RelationshipCategory.step);
      expect(result.name, 'Step-child');
      expect(result.generationDifference, -1);
    });

    test('classifies spouse or partner', () {
      final graph = buildGraph();

      final path = finder.findShortestPath(
        graph: graph,
        startPersonId: 'mother',
        endPersonId: 'father',
      );

      expect(path, isNotNull);

      final result = classifier.classify(
        graph: graph,
        path: path!,
      );

      expect(
        result.category,
        RelationshipCategory.spouseOrPartner,
      );

      expect(result.name, 'Spouse or partner');
    });

    test('classifies unknown parent relationship as Parent', () {
      final graph = buildGraph(
        parentType: ParentRelationshipType.unknown,
      );

      final path = finder.findShortestPath(
        graph: graph,
        startPersonId: 'child',
        endPersonId: 'mother',
      );

      expect(path, isNotNull);

      final result = classifier.classify(
        graph: graph,
        path: path!,
      );

      expect(result.category, RelationshipCategory.parent);
      expect(result.name, 'Parent');
      expect(result.generationDifference, 1);
    });

    test('classifies grandparent', () {
      final graph = buildGenerationGraph(2);

      final path = finder.findShortestPath(
        graph: graph,
        startPersonId: 'person-0',
        endPersonId: 'person-2',
      );

      expect(path, isNotNull);
      expect(path!.length, 2);

      final result = classifier.classify(
        graph: graph,
        path: path,
      );

      expect(result.category, RelationshipCategory.grandparent);
      expect(result.name, 'Grandparent');
      expect(result.generationDifference, 2);
    });

    test('classifies grandchild', () {
      final graph = buildGenerationGraph(2);

      final path = finder.findShortestPath(
        graph: graph,
        startPersonId: 'person-2',
        endPersonId: 'person-0',
      );

      expect(path, isNotNull);
      expect(path!.length, 2);

      final result = classifier.classify(
        graph: graph,
        path: path,
      );

      expect(result.category, RelationshipCategory.grandchild);
      expect(result.name, 'Grandchild');
      expect(result.generationDifference, -2);
    });

    test('classifies great-grandparent', () {
      final graph = buildGenerationGraph(3);

      final path = finder.findShortestPath(
        graph: graph,
        startPersonId: 'person-0',
        endPersonId: 'person-3',
      );

      expect(path, isNotNull);
      expect(path!.length, 3);

      final result = classifier.classify(
        graph: graph,
        path: path,
      );

      expect(result.category, RelationshipCategory.grandparent);
      expect(result.name, 'Great-grandparent');
      expect(result.generationDifference, 3);
    });

    test('classifies great-grandchild', () {
      final graph = buildGenerationGraph(3);

      final path = finder.findShortestPath(
        graph: graph,
        startPersonId: 'person-3',
        endPersonId: 'person-0',
      );

      expect(path, isNotNull);
      expect(path!.length, 3);

      final result = classifier.classify(
        graph: graph,
        path: path,
      );

      expect(result.category, RelationshipCategory.grandchild);
      expect(result.name, 'Great-grandchild');
      expect(result.generationDifference, -3);
    });

    test('supports multiple great generations', () {
      final graph = buildGenerationGraph(5);

      final path = finder.findShortestPath(
        graph: graph,
        startPersonId: 'person-0',
        endPersonId: 'person-5',
      );

      expect(path, isNotNull);
      expect(path!.length, 5);

      final result = classifier.classify(
        graph: graph,
        path: path,
      );

      expect(result.category, RelationshipCategory.grandparent);
      expect(result.name, 'Great-Great-Great-grandparent');
      expect(result.generationDifference, 5);
    });

    test('classifies full siblings', () {
      final graph = buildFullSiblingGraph();

      final path = finder.findShortestPath(
        graph: graph,
        startPersonId: 'child-a',
        endPersonId: 'child-b',
      );

      expect(path, isNotNull);

      final result = classifier.classify(
        graph: graph,
        path: path!,
      );

      expect(result.category, RelationshipCategory.sibling);
      expect(result.name, 'Sibling');
      expect(result.generationDifference, 0);
    });

    test('classifies half siblings', () {
      final graph = buildHalfSiblingGraph();

      final path = finder.findShortestPath(
        graph: graph,
        startPersonId: 'child-a',
        endPersonId: 'child-b',
      );

      expect(path, isNotNull);

      final result = classifier.classify(
        graph: graph,
        path: path!,
      );

      expect(result.category, RelationshipCategory.halfSibling);
      expect(result.name, 'Half-sibling');
      expect(result.generationDifference, 0);
    });

    test('does not classify adoptive-only siblings as biological siblings', () {
      final graph = buildNonBiologicalSiblingGraph(
        ParentRelationshipType.adoptive,
      );

      final path = RelationshipPath(
        startPersonId: 'child-a',
        endPersonId: 'child-b',
        steps: [
          const RelationshipPathStep(
            fromPersonId: 'child-a',
            toPersonId: 'parent',
            type: RelationshipPathStepType.parent,
            parentRelationshipType:
                ParentRelationshipType.adoptive,
          ),
          const RelationshipPathStep(
            fromPersonId: 'parent',
            toPersonId: 'child-b',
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
      expect(result.name, 'Complex relationship');
    });

    test('does not classify step-only siblings as biological siblings', () {
      final graph = buildNonBiologicalSiblingGraph(
        ParentRelationshipType.step,
      );

      final path = RelationshipPath(
        startPersonId: 'child-a',
        endPersonId: 'child-b',
        steps: [
          const RelationshipPathStep(
            fromPersonId: 'child-a',
            toPersonId: 'parent',
            type: RelationshipPathStepType.parent,
            parentRelationshipType: ParentRelationshipType.step,
          ),
          const RelationshipPathStep(
            fromPersonId: 'parent',
            toPersonId: 'child-b',
            type: RelationshipPathStepType.child,
            parentRelationshipType: ParentRelationshipType.step,
          ),
        ],
      );

      final result = classifier.classify(
        graph: graph,
        path: path,
      );

      expect(result.category, RelationshipCategory.complex);
      expect(result.name, 'Complex relationship');
    });
  });
}

FamilyGraph buildGraph({
  ParentRelationshipType parentType =
      ParentRelationshipType.biological,
}) {
  final now = DateTime(2026, 1, 1);

  final people = [
    person('grandmother', now),
    person('mother', now),
    person('father', now),
    person('child', now),
  ];

  final parentRelationship = ParentRelationship(
    id: 'parent-1',
    familyId: 'family',
    parentId: 'mother',
    childId: 'child',
    type: parentType,
    role: ParentRole.mother,
    confidence: Confidence.confirmed,
    createdAt: now,
    updatedAt: now,
  );

  final partnerRelationship = PartnerRelationship(
    id: 'partner-1',
    familyId: 'family',
    personAId: 'mother',
    personBId: 'father',
    type: PartnerRelationshipType.marriage,
    confidence: Confidence.confirmed,
    createdAt: now,
    updatedAt: now,
  );

  return FamilyGraph(
    familyId: 'family',
    people: people,
    parentRelationships: [
      parentRelationship,
    ],
    partnerRelationships: [
      partnerRelationship,
    ],
  );
}

FamilyGraph buildGenerationGraph(int generations) {
  final now = DateTime(2026, 1, 1);

  final people = List.generate(
    generations + 1,
    (index) => Person(
      id: 'person-$index',
      familyId: 'family',
      firstName: 'Person',
      lastName: '$index',
      gender: Gender.unknown,
      createdAt: now,
      updatedAt: now,
    ),
  );

  final parentRelationships = List.generate(
    generations,
    (index) => ParentRelationship(
      id: 'parent-$index',
      familyId: 'family',
      parentId: 'person-${index + 1}',
      childId: 'person-$index',
      type: ParentRelationshipType.biological,
      role: ParentRole.unspecified,
      confidence: Confidence.confirmed,
      createdAt: now,
      updatedAt: now,
    ),
  );

  return FamilyGraph(
    familyId: 'family',
    people: people,
    parentRelationships: parentRelationships,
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