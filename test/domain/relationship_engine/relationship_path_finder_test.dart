import 'package:flutter_test/flutter_test.dart';

import 'package:famility/domain/entities/family_graph.dart';
import 'package:famility/domain/entities/parent_relationship.dart';
import 'package:famility/domain/entities/partner_relationship.dart';
import 'package:famility/domain/entities/person.dart';
import 'package:famility/domain/enums/confidence.dart';
import 'package:famility/domain/enums/parent_relationship_type.dart';
import 'package:famility/domain/enums/partner_relationship_type.dart';
import 'package:famility/domain/relationship_engine/relationship_path_finder.dart';
import 'package:famility/domain/relationship_engine/relationship_path_step.dart';

void main() {
  const finder = RelationshipPathFinder();

  group('RelationshipPathFinder', () {
    test('finds a direct parent path', () {
      final graph = buildBasicGraph();

      final path = finder.findShortestPath(
        graph: graph,
        startPersonId: 'child',
        endPersonId: 'father',
      );

      expect(path, isNotNull);
      expect(path!.length, 1);
      expect(path.steps.first.type, RelationshipPathStepType.parent);
      expect(path.steps.first.fromPersonId, 'child');
      expect(path.steps.first.toPersonId, 'father');
    });

    test('finds a direct child path', () {
      final graph = buildBasicGraph();

      final path = finder.findShortestPath(
        graph: graph,
        startPersonId: 'father',
        endPersonId: 'child',
      );

      expect(path, isNotNull);
      expect(path!.length, 1);
      expect(path.steps.first.type, RelationshipPathStepType.child);
      expect(path.steps.first.fromPersonId, 'father');
      expect(path.steps.first.toPersonId, 'child');
    });

    test('finds a grandparent path', () {
      final graph = buildBasicGraph();

      final path = finder.findShortestPath(
        graph: graph,
        startPersonId: 'child',
        endPersonId: 'grandfather',
      );

      expect(path, isNotNull);
      expect(path!.length, 2);

      expect(
        path.personIds,
        ['child', 'father', 'grandfather'],
      );

      expect(
        path.steps.every(
          (step) => step.type == RelationshipPathStepType.parent,
        ),
        isTrue,
      );
    });

    test('finds a reverse grandchild path', () {
      final graph = buildBasicGraph();

      final path = finder.findShortestPath(
        graph: graph,
        startPersonId: 'grandfather',
        endPersonId: 'child',
      );

      expect(path, isNotNull);
      expect(path!.length, 2);

      expect(
        path.personIds,
        ['grandfather', 'father', 'child'],
      );

      expect(
        path.steps.every(
          (step) => step.type == RelationshipPathStepType.child,
        ),
        isTrue,
      );
    });

    test('finds a partner path', () {
      final graph = buildBasicGraph();

      final path = finder.findShortestPath(
        graph: graph,
        startPersonId: 'father',
        endPersonId: 'mother',
      );

      expect(path, isNotNull);
      expect(path!.length, 1);
      expect(path.steps.first.type, RelationshipPathStepType.partner);
    });

    test('prefers a direct child path over a partner path', () {
      final graph = buildBasicGraph();

      final path = finder.findShortestPath(
        graph: graph,
        startPersonId: 'mother',
        endPersonId: 'child',
      );

      expect(path, isNotNull);
      expect(path!.length, 1);

      expect(
        path.personIds,
        ['mother', 'child'],
      );

      expect(
        path.steps.first.type,
        RelationshipPathStepType.child,
      );
    });

    test('returns a zero-step path for the same person', () {
      final graph = buildBasicGraph();

      final path = finder.findShortestPath(
        graph: graph,
        startPersonId: 'child',
        endPersonId: 'child',
      );

      expect(path, isNotNull);
      expect(path!.isEmpty, isTrue);
      expect(path.length, 0);
    });

    test('returns null for disconnected people', () {
      final graph = buildDisconnectedGraph();

      final path = finder.findShortestPath(
        graph: graph,
        startPersonId: 'child',
        endPersonId: 'stranger',
      );

      expect(path, isNull);
    });

    test('returns no paths for an unknown person', () {
      final graph = buildBasicGraph();

      final paths = finder.findPaths(
        graph: graph,
        startPersonId: 'child',
        endPersonId: 'does-not-exist',
      );

      expect(paths, isEmpty);
    });

    test('finds multiple shortest paths', () {
      final graph = buildMultiplePathGraph();

      final paths = finder.findPaths(
        graph: graph,
        startPersonId: 'start',
        endPersonId: 'end',
        maxPaths: 10,
      );

      expect(paths.length, 2);

      expect(
        paths.every((path) => path.length == 2),
        isTrue,
      );

      final personPaths = paths.map(
        (path) => path.personIds.join('>'),
      );

      expect(
        personPaths,
        containsAll([
          'start>middle1>end',
          'start>middle2>end',
        ]),
      );
    });

    test('respects maxPaths', () {
      final graph = buildMultiplePathGraph();

      final paths = finder.findPaths(
        graph: graph,
        startPersonId: 'start',
        endPersonId: 'end',
        maxPaths: 1,
      );

      expect(paths.length, 1);
    });

    test('respects maxDepth', () {
      final graph = buildBasicGraph();

      final paths = finder.findPaths(
        graph: graph,
        startPersonId: 'child',
        endPersonId: 'grandfather',
        maxDepth: 1,
      );

      expect(paths, isEmpty);
    });

    test('does not create cycles during traversal', () {
      final graph = buildBasicGraph();

      final paths = finder.findPaths(
        graph: graph,
        startPersonId: 'child',
        endPersonId: 'grandfather',
      );

      for (final path in paths) {
        expect(
          path.personIds.length,
          equals(path.personIds.toSet().length),
        );
      }
    });

    test('preserves parent relationship type in path', () {
      final graph = buildAdoptionGraph();

      final path = finder.findShortestPath(
        graph: graph,
        startPersonId: 'child',
        endPersonId: 'adoptive-parent',
      );

      expect(path, isNotNull);
      expect(
        path!.steps.first.parentRelationshipType,
        ParentRelationshipType.adoptive,
      );
    });
  });
}

FamilyGraph buildBasicGraph() {
  return FamilyGraph(
    familyId: 'family-1',
    people: [
      person(id: 'grandfather'),
      person(id: 'father'),
      person(id: 'mother'),
      person(id: 'child'),
    ],
    parentRelationships: [
      parentRelationship(
        id: 'r1',
        parentId: 'grandfather',
        childId: 'father',
      ),
      parentRelationship(
        id: 'r2',
        parentId: 'father',
        childId: 'child',
      ),
      parentRelationship(
        id: 'r3',
        parentId: 'mother',
        childId: 'child',
      ),
    ],
    partnerRelationships: [
      partnerRelationship(
        id: 'r4',
        personAId: 'father',
        personBId: 'mother',
      ),
    ],
  );
}

FamilyGraph buildDisconnectedGraph() {
  return FamilyGraph(
    familyId: 'family-1',
    people: [
      person(id: 'child'),
      person(id: 'father'),
      person(id: 'stranger'),
    ],
    parentRelationships: [
      parentRelationship(
        id: 'r1',
        parentId: 'father',
        childId: 'child',
      ),
    ],
    partnerRelationships: const [],
  );
}

FamilyGraph buildMultiplePathGraph() {
  return FamilyGraph(
    familyId: 'family-1',
    people: [
      person(id: 'start'),
      person(id: 'middle1'),
      person(id: 'middle2'),
      person(id: 'end'),
    ],
    parentRelationships: [
      parentRelationship(
        id: 'r1',
        parentId: 'middle1',
        childId: 'start',
      ),
      parentRelationship(
        id: 'r2',
        parentId: 'middle2',
        childId: 'start',
      ),
      parentRelationship(
        id: 'r3',
        parentId: 'middle1',
        childId: 'end',
      ),
      parentRelationship(
        id: 'r4',
        parentId: 'middle2',
        childId: 'end',
      ),
    ],
    partnerRelationships: const [],
  );
}

FamilyGraph buildAdoptionGraph() {
  return FamilyGraph(
    familyId: 'family-1',
    people: [
      person(id: 'child'),
      person(id: 'adoptive-parent'),
    ],
    parentRelationships: [
      parentRelationship(
        id: 'r1',
        parentId: 'adoptive-parent',
        childId: 'child',
        type: ParentRelationshipType.adoptive,
      ),
    ],
    partnerRelationships: const [],
  );
}

Person person({
  required String id,
  String familyId = 'family-1',
}) {
  final now = DateTime(2026, 1, 1);

  return Person(
    id: id,
    familyId: familyId,
    createdAt: now,
    updatedAt: now,
  );
}

ParentRelationship parentRelationship({
  required String id,
  required String parentId,
  required String childId,
  String familyId = 'family-1',
  ParentRelationshipType type = ParentRelationshipType.biological,
}) {
  final now = DateTime(2026, 1, 1);

  return ParentRelationship(
    id: id,
    familyId: familyId,
    parentId: parentId,
    childId: childId,
    type: type,
    confidence: Confidence.confirmed,
    createdAt: now,
    updatedAt: now,
  );
}

PartnerRelationship partnerRelationship({
  required String id,
  required String personAId,
  required String personBId,
  String familyId = 'family-1',
}) {
  final now = DateTime(2026, 1, 1);

  return PartnerRelationship(
    id: id,
    familyId: familyId,
    personAId: personAId,
    personBId: personBId,
    type: PartnerRelationshipType.marriage,
    createdAt: now,
    updatedAt: now,
  );
}