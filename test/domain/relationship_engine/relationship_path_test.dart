import 'package:flutter_test/flutter_test.dart';

import 'package:famility/domain/enums/parent_relationship_type.dart';
import 'package:famility/domain/relationship_engine/relationship_path.dart';
import 'package:famility/domain/relationship_engine/relationship_path_step.dart';
import 'package:famility/domain/relationship_engine/relationship_result.dart';

void main() {
  group('RelationshipPathStep', () {
    test('creates a parent step', () {
      const step = RelationshipPathStep(
        fromPersonId: 'p1',
        toPersonId: 'p2',
        type: RelationshipPathStepType.parent,
        parentRelationshipType: ParentRelationshipType.biological,
      );

      expect(step.fromPersonId, 'p1');
      expect(step.toPersonId, 'p2');
      expect(step.isParentStep, isTrue);
      expect(step.isChildStep, isFalse);
      expect(step.isPartnerStep, isFalse);
      expect(
        step.parentRelationshipType,
        ParentRelationshipType.biological,
      );
    });

    test('creates a child step', () {
      const step = RelationshipPathStep(
        fromPersonId: 'p2',
        toPersonId: 'p1',
        type: RelationshipPathStepType.child,
      );

      expect(step.isChildStep, isTrue);
      expect(step.isParentStep, isFalse);
    });

    test('creates a partner step', () {
      const step = RelationshipPathStep(
        fromPersonId: 'p1',
        toPersonId: 'p2',
        type: RelationshipPathStepType.partner,
      );

      expect(step.isPartnerStep, isTrue);
    });

    test('supports equality', () {
      const first = RelationshipPathStep(
        fromPersonId: 'p1',
        toPersonId: 'p2',
        type: RelationshipPathStepType.parent,
        parentRelationshipType: ParentRelationshipType.adoptive,
      );

      const second = RelationshipPathStep(
        fromPersonId: 'p1',
        toPersonId: 'p2',
        type: RelationshipPathStepType.parent,
        parentRelationshipType: ParentRelationshipType.adoptive,
      );

      expect(first, equals(second));
      expect(first.hashCode, equals(second.hashCode));
    });
  });

  group('RelationshipPath', () {
    test('creates a path', () {
      final path = RelationshipPath(
        startPersonId: 'p1',
        endPersonId: 'p3',
        steps: const [
          RelationshipPathStep(
            fromPersonId: 'p1',
            toPersonId: 'p2',
            type: RelationshipPathStepType.parent,
          ),
          RelationshipPathStep(
            fromPersonId: 'p2',
            toPersonId: 'p3',
            type: RelationshipPathStepType.parent,
          ),
        ],
      );

      expect(path.startPersonId, 'p1');
      expect(path.endPersonId, 'p3');
      expect(path.length, 2);
      expect(path.isDirect, isFalse);
      expect(path.isEmpty, isFalse);
    });

    test('returns all person IDs in path order', () {
      final path = RelationshipPath(
        startPersonId: 'p1',
        endPersonId: 'p4',
        steps: const [
          RelationshipPathStep(
            fromPersonId: 'p1',
            toPersonId: 'p2',
            type: RelationshipPathStepType.parent,
          ),
          RelationshipPathStep(
            fromPersonId: 'p2',
            toPersonId: 'p3',
            type: RelationshipPathStepType.parent,
          ),
          RelationshipPathStep(
            fromPersonId: 'p3',
            toPersonId: 'p4',
            type: RelationshipPathStepType.parent,
          ),
        ],
      );

      expect(
        path.personIds,
        ['p1', 'p2', 'p3', 'p4'],
      );
    });

    test('detects people contained in path', () {
      final path = RelationshipPath(
        startPersonId: 'p1',
        endPersonId: 'p3',
        steps: const [
          RelationshipPathStep(
            fromPersonId: 'p1',
            toPersonId: 'p2',
            type: RelationshipPathStepType.parent,
          ),
          RelationshipPathStep(
            fromPersonId: 'p2',
            toPersonId: 'p3',
            type: RelationshipPathStepType.parent,
          ),
        ],
      );

      expect(path.containsPerson('p1'), isTrue);
      expect(path.containsPerson('p2'), isTrue);
      expect(path.containsPerson('p3'), isTrue);
      expect(path.containsPerson('p4'), isFalse);
    });

    test('detects step types', () {
      final path = RelationshipPath(
        startPersonId: 'p1',
        endPersonId: 'p3',
        steps: const [
          RelationshipPathStep(
            fromPersonId: 'p1',
            toPersonId: 'p2',
            type: RelationshipPathStepType.partner,
          ),
          RelationshipPathStep(
            fromPersonId: 'p2',
            toPersonId: 'p3',
            type: RelationshipPathStepType.child,
          ),
        ],
      );

      expect(
        path.containsStepType(RelationshipPathStepType.partner),
        isTrue,
      );

      expect(
        path.containsStepType(RelationshipPathStepType.child),
        isTrue,
      );

      expect(
        path.containsStepType(RelationshipPathStepType.parent),
        isFalse,
      );
    });

    test('supports direct paths', () {
      final path = RelationshipPath(
        startPersonId: 'p1',
        endPersonId: 'p2',
        steps: const [
          RelationshipPathStep(
            fromPersonId: 'p1',
            toPersonId: 'p2',
            type: RelationshipPathStepType.partner,
          ),
        ],
      );

      expect(path.length, 1);
      expect(path.isDirect, isTrue);
    });

    test('supports equality', () {
      final first = RelationshipPath(
        startPersonId: 'p1',
        endPersonId: 'p3',
        steps: const [
          RelationshipPathStep(
            fromPersonId: 'p1',
            toPersonId: 'p2',
            type: RelationshipPathStepType.parent,
          ),
          RelationshipPathStep(
            fromPersonId: 'p2',
            toPersonId: 'p3',
            type: RelationshipPathStepType.parent,
          ),
        ],
      );

      final second = RelationshipPath(
        startPersonId: 'p1',
        endPersonId: 'p3',
        steps: const [
          RelationshipPathStep(
            fromPersonId: 'p1',
            toPersonId: 'p2',
            type: RelationshipPathStepType.parent,
          ),
          RelationshipPathStep(
            fromPersonId: 'p2',
            toPersonId: 'p3',
            type: RelationshipPathStepType.parent,
          ),
        ],
      );

      expect(first, equals(second));
      expect(first.hashCode, equals(second.hashCode));
    });
  });

  group('RelationshipResult', () {
    test('represents a related person', () {
      final path = RelationshipPath(
        startPersonId: 'p1',
        endPersonId: 'p2',
        steps: const [
          RelationshipPathStep(
            fromPersonId: 'p1',
            toPersonId: 'p2',
            type: RelationshipPathStepType.parent,
          ),
        ],
      );

      final result = RelationshipResult(
        personAId: 'p1',
        personBId: 'p2',
        type: RelationshipResultType.conventional,
        relationshipName: 'Parent',
        primaryPath: path,
      );

      expect(result.isRelated, isTrue);
      expect(result.hasPath, isTrue);
      expect(result.pathCount, 1);
      expect(result.relationshipName, 'Parent');
    });

    test('represents unrelated people', () {
      const result = RelationshipResult(
        personAId: 'p1',
        personBId: 'p2',
        type: RelationshipResultType.unrelated,
      );

      expect(result.isRelated, isFalse);
      expect(result.hasPath, isFalse);
      expect(result.pathCount, 0);
      expect(result.allPaths, isEmpty);
    });

    test('supports additional relationship paths', () {
      final path1 = RelationshipPath(
        startPersonId: 'p1',
        endPersonId: 'p4',
        steps: const [
          RelationshipPathStep(
            fromPersonId: 'p1',
            toPersonId: 'p2',
            type: RelationshipPathStepType.parent,
          ),
          RelationshipPathStep(
            fromPersonId: 'p2',
            toPersonId: 'p4',
            type: RelationshipPathStepType.parent,
          ),
        ],
      );

      final path2 = RelationshipPath(
        startPersonId: 'p1',
        endPersonId: 'p4',
        steps: const [
          RelationshipPathStep(
            fromPersonId: 'p1',
            toPersonId: 'p3',
            type: RelationshipPathStepType.parent,
          ),
          RelationshipPathStep(
            fromPersonId: 'p3',
            toPersonId: 'p4',
            type: RelationshipPathStepType.parent,
          ),
        ],
      );

      final result = RelationshipResult(
        personAId: 'p1',
        personBId: 'p4',
        type: RelationshipResultType.conventional,
        relationshipName: 'Grandparent',
        primaryPath: path1,
        additionalPaths: [path2],
      );

      expect(result.hasAdditionalPaths, isTrue);
      expect(result.pathCount, 2);
      expect(result.allPaths, [path1, path2]);
    });
  });
}