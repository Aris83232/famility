import 'package:flutter_test/flutter_test.dart';

import 'package:famility/domain/entities/parent_relationship.dart';
import 'package:famility/domain/entities/partner_relationship.dart';
import 'package:famility/domain/entities/relationship_event.dart';
import 'package:famility/domain/enums/confidence.dart';
import 'package:famility/domain/enums/parent_relationship_type.dart';
import 'package:famility/domain/enums/parent_role.dart';
import 'package:famility/domain/enums/partner_relationship_type.dart';
import 'package:famility/domain/enums/relationship_event_type.dart';
import 'package:famility/domain/value_objects/family_date.dart';

void main() {
  final timestamp = DateTime(2026, 1, 1);

  group('ParentRelationship', () {
    test('stores parent and child correctly', () {
      final relationship = ParentRelationship(
        id: 'relationship-1',
        familyId: 'family-1',
        parentId: 'person-1',
        childId: 'person-2',
        type: ParentRelationshipType.biological,
        role: ParentRole.mother,
        confidence: Confidence.confirmed,
        createdAt: timestamp,
        updatedAt: timestamp,
      );

      expect(relationship.parentId, 'person-1');
      expect(relationship.childId, 'person-2');
      expect(relationship.type, ParentRelationshipType.biological);
      expect(relationship.role, ParentRole.mother);
      expect(relationship.confidence, Confidence.confirmed);
    });
  });

  group('PartnerRelationship', () {
    test('supports gender-neutral partners', () {
      final relationship = PartnerRelationship(
        id: 'relationship-1',
        familyId: 'family-1',
        personAId: 'person-1',
        personBId: 'person-2',
        type: PartnerRelationshipType.marriage,
        confidence: Confidence.confirmed,
        createdAt: timestamp,
        updatedAt: timestamp,
      );

      expect(relationship.personAId, 'person-1');
      expect(relationship.personBId, 'person-2');
      expect(relationship.type, PartnerRelationshipType.marriage);
    });
  });

  group('RelationshipEvent', () {
    test('stores historical relationship events', () {
      final event = RelationshipEvent(
        id: 'event-1',
        relationshipId: 'relationship-1',
        type: RelationshipEventType.married,
        date: const FamilyDate.year(2020),
        confidence: Confidence.confirmed,
        createdAt: timestamp,
        updatedAt: timestamp,
      );

      expect(event.type, RelationshipEventType.married);
      expect(event.date, const FamilyDate.year(2020));
    });
  });
}
