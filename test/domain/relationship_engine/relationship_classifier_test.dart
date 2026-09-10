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
    });

    test('classifies an unsupported multi-step path as Complex relationship', () {
      final graph = buildGraph();

      final path = RelationshipPath(
        startPersonId: 'child',
        endPersonId: 'grandmother',
        steps: [
          const RelationshipPathStep(
            fromPersonId: 'child',
            toPersonId: 'mother',
            type: RelationshipPathStepType.parent,
            parentRelationshipType:
                ParentRelationshipType.biological,
          ),
          const RelationshipPathStep(
            fromPersonId: 'mother',
            toPersonId: 'grandmother',
            type: RelationshipPathStepType.parent,
            parentRelationshipType:
                ParentRelationshipType.biological,
          ),
        ],
      );

      final result = classifier.classify(
        graph: graph,
        path: path,
      );

      expect(result.category, RelationshipCategory.grandparent);
      expect(result.name, 'Grandparent');
      expect(result.generationDifference, 2);
    });
  });

  group('Generation relationships', () {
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
  });
}

FamilyGraph buildGraph({
  ParentRelationshipType parentType =
      ParentRelationshipType.biological,
}) {
  final now = DateTime(2026, 1, 1);

  Person person(String id) {
    return Person(
      id: id,
      familyId: 'family',
      firstName: id,
      gender: Gender.unknown,
      createdAt: now,
      updatedAt: now,
    );
  }

  final people = [
    person('grandmother'),
    person('mother'),
    person('father'),
    person('child'),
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
    parentRelationships: [parentRelationship],
    partnerRelationships: [partnerRelationship],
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