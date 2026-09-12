import 'package:flutter_test/flutter_test.dart';

import 'package:famility/application/commands/delete_person.dart';
import 'package:famility/application/commands/restore_person.dart';
import 'package:famility/application/commands/update_person.dart';
import 'package:famility/application/services/person_service.dart';
import 'package:famility/domain/entities/person.dart';
import 'package:famility/domain/enums/gender.dart';
import 'package:famility/domain/repositories/person_repository.dart';

class FakePersonRepository implements PersonRepository {
  final Map<String, Person> people = {};

  int saveCalls = 0;
  int deleteCalls = 0;
  int restoreCalls = 0;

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
    saveCalls++;
    people[person.id] = person;
  }

  @override
  Future<void> softDelete(String personId) async {
    deleteCalls++;
  }

  @override
  Future<void> restore(String personId) async {
    restoreCalls++;
  }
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
  test('UpdatePerson saves the updated person', () async {
    final repository = FakePersonRepository();
    final service = PersonService(repository);
    final command = UpdatePerson(service);

    final person = createPerson();

    final result = await command.execute(person);

    expect(result.isValid, isTrue);
    expect(repository.saveCalls, 1);
    expect(repository.people[person.id], person);
  });

  test('UpdatePerson rejects invalid data', () async {
    final repository = FakePersonRepository();
    final service = PersonService(repository);
    final command = UpdatePerson(service);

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
    expect(repository.saveCalls, 0);
  });

  test('DeletePerson delegates deletion', () async {
    final repository = FakePersonRepository();
    final service = PersonService(repository);
    final command = DeletePerson(service);

    await command.execute('person-001');

    expect(repository.deleteCalls, 1);
  });

  test('RestorePerson delegates restoration', () async {
    final repository = FakePersonRepository();
    final service = PersonService(repository);
    final command = RestorePerson(service);

    await command.execute('person-001');

    expect(repository.restoreCalls, 1);
  });
}
