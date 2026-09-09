import 'package:flutter_test/flutter_test.dart';

import 'package:famility/domain/entities/family_graph.dart';
import 'package:famility/domain/entities/parent_relationship.dart';
import 'package:famility/domain/entities/partner_relationship.dart';
import 'package:famility/domain/entities/person.dart';
import 'package:famility/domain/enums/confidence.dart';
import 'package:famility/domain/enums/parent_relationship_type.dart';
import 'package:famility/domain/enums/partner_relationship_type.dart';

void main() {
  final graph = buildGraph();

  group('FamilyGraph', () {
    test('finds a person by ID', () {
      final person = graph.personById('p1');

      expect(person, isNotNull);
      expect(person!.id, 'p1');
    });

    test('returns null for an unknown person ID', () {
      expect(graph.personById('does-not-exist'), isNull);
    });

    test('returns active people only', () {
      expect(graph.activePeople.length, 4);
      expect(
        graph.activePeople.any((person) => person.id == 'deleted'),
        isFalse,
      );
    });

    test('returns parents of a child', () {
      final relationships = graph.parentsOf('p3');

      expect(relationships.length, 2);
      expect(
        relationships.map((relationship) => relationship.parentId),
        containsAll(['p1', 'p2']),
      );
    });

    test('returns children of a parent', () {
      final relationships = graph.childrenOf('p1');

      expect(relationships.length, 1);
      expect(relationships.first.childId, 'p3');
    });

    test('returns actual parent people', () {
      final parents = graph.parentPeopleOf('p3');

      expect(parents.length, 2);
      expect(
        parents.map((person) => person.id),
        containsAll(['p1', 'p2']),
      );
    });

    test('returns actual child people', () {
      final children = graph.childPeopleOf('p1');

      expect(children.length, 1);
      expect(children.first.id, 'p3');
    });

    test('returns partners in either direction', () {
      final p1Partners = graph.partnerPeopleOf('p1');
      final p4Partners = graph.partnerPeopleOf('p4');

      expect(p1Partners.length, 1);
      expect(p1Partners.first.id, 'p4');

      expect(p4Partners.length, 1);
      expect(p4Partners.first.id, 'p1');
    });

    test('detects parent-child relationship', () {
      expect(graph.areParentAndChild('p1', 'p3'), isTrue);
      expect(graph.areParentAndChild('p3', 'p1'), isFalse);
    });

    test('detects partner relationship regardless of direction', () {
      expect(graph.arePartners('p1', 'p4'), isTrue);
      expect(graph.arePartners('p4', 'p1'), isTrue);
    });

    test('ignores deleted relationships', () {
      expect(graph.parentsOf('p4'), isEmpty);
    });

    test('ignores relationships involving deleted people', () {
      expect(graph.parentsOf('deleted'), isEmpty);
      expect(graph.childrenOf('deleted'), isEmpty);
      expect(graph.partnersOf('deleted'), isEmpty);
    });

    test('ignores relationships from another family', () {
      final otherFamilyGraph = FamilyGraph(
        familyId: 'family-1',
        people: [
          person(id: 'p1'),
          person(id: 'p2'),
        ],
        parentRelationships: [
          parentRelationship(
            id: 'other',
            familyId: 'family-2',
            parentId: 'p1',
            childId: 'p2',
          ),
        ],
        partnerRelationships: const [],
      );

      expect(otherFamilyGraph.parentsOf('p2'), isEmpty);
    });

    test('ignores relationships referencing unknown people', () {
      final invalidReferenceGraph = FamilyGraph(
        familyId: 'family-1',
        people: [
          person(id: 'p1'),
          person(id: 'p2'),
        ],
        parentRelationships: [
          parentRelationship(
            id: 'invalid',
            parentId: 'unknown',
            childId: 'p2',
          ),
        ],
        partnerRelationships: const [],
      );

      expect(invalidReferenceGraph.parentsOf('p2'), isEmpty);
    });

    test('supports multiple partners', () {
      final multiplePartners = FamilyGraph(
        familyId: 'family-1',
        people: [
          person(id: 'p1'),
          person(id: 'p2'),
          person(id: 'p3'),
        ],
        parentRelationships: const [],
        partnerRelationships: [
          partnerRelationship(
            id: 'r1',
            personAId: 'p1',
            personBId: 'p2',
          ),
          partnerRelationship(
            id: 'r2',
            personAId: 'p1',
            personBId: 'p3',
          ),
        ],
      );

      final partners = multiplePartners.partnerPeopleOf('p1');

      expect(partners.length, 2);
      expect(
        partners.map((person) => person.id),
        containsAll(['p2', 'p3']),
      );
    });
  });
}

FamilyGraph buildGraph() {
  return FamilyGraph(
    familyId: 'family-1',
    people: [
      person(id: 'p1'),
      person(id: 'p2'),
      person(id: 'p3'),
      person(id: 'p4'),
      person(id: 'deleted', deletedAt: DateTime(2026, 1, 2)),
    ],
    parentRelationships: [
      parentRelationship(
        id: 'r1',
        parentId: 'p1',
        childId: 'p3',
      ),
      parentRelationship(
        id: 'r2',
        parentId: 'p2',
        childId: 'p3',
      ),
      parentRelationship(
        id: 'deleted-parent',
        parentId: 'p1',
        childId: 'p4',
        deletedAt: DateTime(2026, 1, 2),
      ),
      parentRelationship(
        id: 'deleted-person',
        parentId: 'deleted',
        childId: 'p4',
      ),
    ],
    partnerRelationships: [
      partnerRelationship(
        id: 'r3',
        personAId: 'p1',
        personBId: 'p4',
      ),
      partnerRelationship(
        id: 'deleted-partner',
        personAId: 'p2',
        personBId: 'deleted',
        deletedAt: DateTime(2026, 1, 2),
      ),
    ],
  );
}

Person person({
  required String id,
  String familyId = 'family-1',
  DateTime? deletedAt,
}) {
  final now = DateTime(2026, 1, 1);

  return Person(
    id: id,
    familyId: familyId,
    createdAt: now,
    updatedAt: now,
    deletedAt: deletedAt,
  );
}

ParentRelationship parentRelationship({
  required String id,
  required String parentId,
  required String childId,
  String familyId = 'family-1',
  ParentRelationshipType type = ParentRelationshipType.biological,
  Confidence confidence = Confidence.confirmed,
  DateTime? deletedAt,
}) {
  final now = DateTime(2026, 1, 1);

  return ParentRelationship(
    id: id,
    familyId: familyId,
    parentId: parentId,
    childId: childId,
    type: type,
    confidence: confidence,
    createdAt: now,
    updatedAt: now,
    deletedAt: deletedAt,
  );
}

PartnerRelationship partnerRelationship({
  required String id,
  required String personAId,
  required String personBId,
  String familyId = 'family-1',
  DateTime? deletedAt,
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
    deletedAt: deletedAt,
  );
}