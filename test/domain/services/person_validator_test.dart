import 'package:flutter_test/flutter_test.dart';

import 'package:famility/domain/entities/person.dart';
import 'package:famility/domain/enums/date_qualifier.dart';
import 'package:famility/domain/enums/gender.dart';
import 'package:famility/domain/services/person_validator.dart';
import 'package:famility/domain/value_objects/family_date.dart';

Person createTestPerson({
  String familyId = 'family-1',
  String? firstName = 'Aris',
  String? middleName,
  String? lastName,
  String? displayName,
  Gender gender = Gender.unknown,
  FamilyDate? birthDate,
  FamilyDate? deathDate,
}) {
  final now = DateTime(2026, 9, 12);

  return Person(
    id: 'person-1',
    familyId: familyId,
    firstName: firstName,
    middleName: middleName,
    lastName: lastName,
    displayName: displayName,
    gender: gender,
    birthDate: birthDate,
    deathDate: deathDate,
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  const validator = PersonValidator();

  test('accepts a valid person', () {
    final person = createTestPerson(
      firstName: 'Aris',
      lastName: 'Pathan',
      birthDate: const FamilyDate.day(
        2000,
        5,
        10,
      ),
    );

    final result = validator.validate(person);

    expect(result.isValid, isTrue);
    expect(result.errors, isEmpty);
  });

  test('rejects a person without a family', () {
    final person = createTestPerson(
      familyId: '',
      firstName: 'Aris',
    );

    final result = validator.validate(person);

    expect(result.isValid, isFalse);
    expect(
      result.errors.any(
        (error) => error.code == 'family_id_required',
      ),
      isTrue,
    );
  });

  test('allows an unknown person without a name', () {
    final person = createTestPerson(
      firstName: null,
      middleName: null,
      lastName: null,
      displayName: null,
    );

    final result = validator.validate(person);

    expect(result.isValid, isTrue);
    expect(result.errors, isEmpty);
  });

  test('identifies a person with no name as an unknown person', () {
    final person = createTestPerson(
      firstName: null,
      middleName: null,
      lastName: null,
      displayName: null,
    );

    expect(person.isUnknownPerson, isTrue);
  });

  test('rejects death date before birth date', () {
    final person = createTestPerson(
      firstName: 'Aris',
      birthDate: const FamilyDate.day(
        2000,
        5,
        10,
      ),
      deathDate: const FamilyDate.day(
        1999,
        5,
        10,
      ),
    );

    final result = validator.validate(person);

    expect(result.isValid, isFalse);
    expect(
      result.errors.any(
        (error) => error.code == 'death_before_birth',
      ),
      isTrue,
    );
  });

  test('allows approximate dates without strict ordering', () {
    final person = createTestPerson(
      firstName: 'Aris',
      birthDate: const FamilyDate.year(
        2000,
        qualifier: DateQualifier.approximate,
      ),
      deathDate: const FamilyDate.year(
        2000,
      ),
    );

    final result = validator.validate(person);

    expect(result.isValid, isTrue);
    expect(
      result.errors.where(
        (error) => error.code == 'death_before_birth',
      ),
      isEmpty,
    );
  });

  test('warns when death is known but birth is unknown', () {
    final person = createTestPerson(
      firstName: 'Aris',
      deathDate: const FamilyDate.year(2020),
    );

    final result = validator.validate(person);

    expect(result.isValid, isTrue);
    expect(
      result.warnings.any(
        (warning) => warning.code == 'death_without_birth',
      ),
      isTrue,
    );
  });
}