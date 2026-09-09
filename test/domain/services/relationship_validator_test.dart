import 'package:flutter_test/flutter_test.dart';

import 'package:famility/domain/entities/parent_relationship.dart';
import 'package:famility/domain/entities/partner_relationship.dart';
import 'package:famility/domain/entities/person.dart';
import 'package:famility/domain/enums/confidence.dart';
import 'package:famility/domain/enums/gender.dart';
import 'package:famility/domain/enums/parent_relationship_type.dart';
import 'package:famility/domain/services/relationship_validator.dart';

void main() {
  final validator = const RelationshipValidator();

  final people = [
    person(id: 'p1'),
    person(id: 'p2'),
    person(id: 'p3'),
    person(id: 'p4'),
  ];

  group('Parent relationship validation', () {
    test('rejects self-parent relationship', () {
      final result = validator.validateParentRelationship(
        proposed: parentRelationship(
          id: 'r1',
          parentId: 'p1',
          childId: 'p1',
        ),
        people: people,
        parentRelationships: const [],
      );

      expect(result.isValid, isFalse);
      expect(
        result.errors.any(
          (error) => error.code == 'self_parent',
        ),
        isTrue,
      );
    });

    test('rejects duplicate parent relationship', () {
      final existing = [
        parentRelationship(
          id: 'r1',
          parentId: 'p1',
          childId: 'p2',
        ),
      ];

      final result = validator.validateParentRelationship(
        proposed: parentRelationship(
          id: 'r2',
          parentId: 'p1',
          childId: 'p2',
        ),
        people: people,
        parentRelationships: existing,
      );

      expect(result.isValid, isFalse);
      expect(
        result.errors.any(
          (error) => error.code == 'duplicate_parent_relationship',
        ),
        isTrue,
      );
    });

    test('warns when adding a third biological parent', () {
      final existing = [
        parentRelationship(
          id: 'r1',
          parentId: 'p1',
          childId: 'p2',
        ),
        parentRelationship(
          id: 'r2',
          parentId: 'p3',
          childId: 'p2',
        ),
      ];

      final result = validator.validateParentRelationship(
        proposed: parentRelationship(
          id: 'r3',
          parentId: 'p4',
          childId: 'p2',
          familyId: 'family-1',
        ),
        people: people,
        parentRelationships: existing,
      );

      expect(result.isValid, isTrue);
      expect(result.hasWarnings, isTrue);
      expect(
        result.warnings.any(
          (warning) => warning.code == 'more_than_two_biological_parents',
        ),
        isTrue,
      );
    });

    test('rejects relationship when family does not match', () {
      final result = validator.validateParentRelationship(
        proposed: parentRelationship(
          id: 'r1',
          parentId: 'p4',
          childId: 'p2',
          familyId: 'family-1',
        ),
        people: [
          person(id: 'p2', familyId: 'family-1'),
          person(id: 'p4', familyId: 'family-2'),
        ],
        parentRelationships: const [],
      );

      expect(result.isValid, isFalse);
      expect(
        result.errors.any(
          (error) => error.code == 'family_mismatch',
        ),
        isTrue,
      );
    });

    test('rejects circular ancestry', () {
      final existing = [
        parentRelationship(
          id: 'r1',
          parentId: 'p2',
          childId: 'p3',
        ),
        parentRelationship(
          id: 'r2',
          parentId: 'p3',
          childId: 'p1',
        ),
      ];

      final result = validator.validateParentRelationship(
        proposed: parentRelationship(
          id: 'r3',
          parentId: 'p1',
          childId: 'p2',
        ),
        people: people,
        parentRelationships: existing,
      );

      expect(result.isValid, isFalse);
      expect(
        result.errors.any(
          (error) => error.code == 'parent_cycle',
        ),
        isTrue,
      );
    });
  });

  group('Partner relationship validation', () {
    test('rejects self-partner relationship', () {
      final result = validator.validatePartnerRelationship(
        proposed: partnerRelationship(
          id: 'r1',
          personAId: 'p1',
          personBId: 'p1',
        ),
        people: people,
        partnerRelationships: const [],
      );

      expect(result.isValid, isFalse);
      expect(
        result.errors.any(
          (error) => error.code == 'self_partner',
        ),
        isTrue,
      );
    });

    test('rejects duplicate partner relationship in reverse order', () {
      final existing = [
        partnerRelationship(
          id: 'r1',
          personAId: 'p1',
          personBId: 'p2',
        ),
      ];

      final result = validator.validatePartnerRelationship(
        proposed: partnerRelationship(
          id: 'r2',
          personAId: 'p2',
          personBId: 'p1',
        ),
        people: people,
        partnerRelationships: existing,
      );

      expect(result.isValid, isFalse);
      expect(
        result.errors.any(
          (error) => error.code == 'duplicate_partner_relationship',
        ),
        isTrue,
      );
    });
  });
}

Person person({
  required String id,
  String familyId = 'family-1',
  Gender gender = Gender.unknown,
}) {
  final now = DateTime(2026, 1, 1);

  return Person(
    id: id,
    familyId: familyId,
    gender: gender,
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
  Confidence confidence = Confidence.confirmed,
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
    createdAt: now,
    updatedAt: now,
  );
}