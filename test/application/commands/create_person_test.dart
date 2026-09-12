import 'package:flutter_test/flutter_test.dart';

import 'package:famility/application/commands/create_person.dart';
import 'package:famility/application/services/person_service.dart';
import 'package:famility/domain/entities/person.dart';
import 'package:famility/domain/enums/gender.dart';
import 'package:famility/domain/repositories/person_repository.dart';

class FakePersonRepository implements PersonRepository {
  final Map<String, Person> people = {};

  @override
  Future<Person?> getById(
    String personId, {
    bool includeDeleted = false,
  }) async {
    return people[personId];
  }

  @override
  Future<List<Person>> getByFamilyId(
    String familyId, {
    bool includeDeleted = false,
  }) async {
    return people.values
        .where((person) => person.familyId == familyId)
        .toList();
  }

  @override
  Future<void> save(Person person) async {
    people[person.id] = person;
  }

  @override
  Future<void> softDelete(String personId) async {}

  @override
  Future<void> restore(String personId) async {}
}

Person createPerson() {
  final now = DateTime.utc(2026, 1, 1);

  return Person(
    id: 'person-001',
    familyId: 'family-001',
    firstName: 'John',
    lastName: 'Doe',
    displayName: 'John Doe',
    gender: Gender.male,
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  test('CreatePerson saves a valid person', () async {
    final repository = FakePersonRepository();
    final service = PersonService(repository);
    final command = CreatePerson(service);

    final person = createPerson();

    final result = await command.execute(person);

    expect(result.isValid, isTrue);
    expect(repository.people[person.id], person);
  });

  test('CreatePerson rejects an invalid person', () async {
    final repository = FakePersonRepository();
    final service = PersonService(repository);
    final command = CreatePerson(service);

    final person = createPerson();

    final invalidPerson = Person(
      id: person.id,
      familyId: '',
      firstName: person.firstName,
      middleName: person.middleName,
      lastName: person.lastName,
      displayName: person.displayName,
      gender: person.gender,
      birthDate: person.birthDate,
      deathDate: person.deathDate,
      birthPlace: person.birthPlace,
      deathPlace: person.deathPlace,
      biography: person.biography,
      notes: person.notes,
      createdAt: person.createdAt,
      updatedAt: person.updatedAt,
      deletedAt: person.deletedAt,
    );

    final result = await command.execute(invalidPerson);

    expect(result.isValid, isFalse);
    expect(repository.people, isEmpty);
  });
}
