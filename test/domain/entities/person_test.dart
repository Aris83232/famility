import 'package:flutter_test/flutter_test.dart';

import 'package:famility/domain/entities/person.dart';
import 'package:famility/domain/enums/gender.dart';

void main() {
  final createdAt = DateTime(2026, 1, 1);

  group('Person', () {
    test('uses display name when available', () {
      final person = Person(
        id: 'person-1',
        familyId: 'family-1',
        firstName: 'Aris',
        lastName: 'Pathan',
        displayName: 'Aris',
        createdAt: createdAt,
        updatedAt: createdAt,
      );

      expect(person.name, 'Aris');
    });

    test('builds name from name components', () {
      final person = Person(
        id: 'person-1',
        familyId: 'family-1',
        firstName: 'Aris',
        middleName: 'A',
        lastName: 'Pathan',
        createdAt: createdAt,
        updatedAt: createdAt,
      );

      expect(person.name, 'Aris A Pathan');
    });

    test('returns Unknown person when no name exists', () {
      final person = Person(
        id: 'person-1',
        familyId: 'family-1',
        createdAt: createdAt,
        updatedAt: createdAt,
      );

      expect(person.name, 'Unknown person');
      expect(person.isUnknownPerson, isTrue);
    });

    test('supports gender', () {
      final person = Person(
        id: 'person-1',
        familyId: 'family-1',
        gender: Gender.nonBinary,
        createdAt: createdAt,
        updatedAt: createdAt,
      );

      expect(person.gender, Gender.nonBinary);
    });

    test('uses ID for equality', () {
      final person1 = Person(
        id: 'person-1',
        familyId: 'family-1',
        firstName: 'Person One',
        createdAt: createdAt,
        updatedAt: createdAt,
      );

      final person2 = Person(
        id: 'person-1',
        familyId: 'family-2',
        firstName: 'Person Two',
        createdAt: createdAt,
        updatedAt: createdAt,
      );

      expect(person1, equals(person2));
    });

    test('reports soft-deleted state', () {
      final person = Person(
        id: 'person-1',
        familyId: 'family-1',
        createdAt: createdAt,
        updatedAt: createdAt,
        deletedAt: DateTime(2026, 2, 1),
      );

      expect(person.isDeleted, isTrue);
    });
  });
}
