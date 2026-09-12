import 'package:flutter_test/flutter_test.dart';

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
    final person = people[personId];

    if (person == null) {
      return null;
    }

    if (!includeDeleted && person.isDeleted) {
      return null;
    }

    return person;
  }

  @override
  Future<List<Person>> getByFamilyId(
    String familyId, {
    bool includeDeleted = false,
  }) async {
    return people.values.where((person) {
      if (person.familyId != familyId) {
        return false;
      }

      if (!includeDeleted && person.isDeleted) {
        return false;
      }

      return true;
    }).toList();
  }

  @override
  Future<void> save(Person person) async {
    people[person.id] = person;
  }

  @override
  Future<void> softDelete(String personId) async {
    final person = people[personId];

    if (person == null) {
      return;
    }

    final now = DateTime.now();

    people[personId] = Person(
      id: person.id,
      familyId: person.familyId,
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
      updatedAt: now,
      deletedAt: now,
    );
  }

  @override
  Future<void> restore(String personId) async {
    final person = people[personId];

    if (person == null) {
      return;
    }

    people[personId] = Person(
      id: person.id,
      familyId: person.familyId,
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
      updatedAt: DateTime.now(),
      deletedAt: null,
    );
  }
}

Person createTestPerson({
  required String id,
  required String familyId,
  required String firstName,
}) {
  final now = DateTime(2026, 9, 12);

  return Person(
    id: id,
    familyId: familyId,
    firstName: firstName,
    gender: Gender.unknown,
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  late FakePersonRepository repository;
  late PersonService service;

  setUp(() {
    repository = FakePersonRepository();
    service = PersonService(repository);
  });

  test('saves and retrieves a person', () async {
    final person = createTestPerson(
      id: 'person-1',
      familyId: 'family-1',
      firstName: 'Aris',
    );

    await service.savePerson(person);

    final result = await service.getPerson('person-1');

    expect(result, person);
  });

  test('gets all people in a family', () async {
    await service.savePerson(
      createTestPerson(
        id: 'person-1',
        familyId: 'family-1',
        firstName: 'Aris',
      ),
    );

    await service.savePerson(
      createTestPerson(
        id: 'person-2',
        familyId: 'family-1',
        firstName: 'Person Two',
      ),
    );

    await service.savePerson(
      createTestPerson(
        id: 'person-3',
        familyId: 'family-2',
        firstName: 'Person Three',
      ),
    );

    final results = await service.getPeople('family-1');

    expect(results.length, 2);
    expect(
      results.map((person) => person.id),
      containsAll(<String>[
        'person-1',
        'person-2',
      ]),
    );
  });

  test('soft deletes a person', () async {
    final person = createTestPerson(
      id: 'person-4',
      familyId: 'family-1',
      firstName: 'Deleted',
    );

    await service.savePerson(person);
    await service.deletePerson(person.id);

    expect(
      await service.getPerson(person.id),
      isNull,
    );

    expect(
      await service.getPerson(
        person.id,
        includeDeleted: true,
      ),
      isNotNull,
    );
  });

  test('restores a deleted person', () async {
    final person = createTestPerson(
      id: 'person-5',
      familyId: 'family-1',
      firstName: 'Restored',
    );

    await service.savePerson(person);
    await service.deletePerson(person.id);
    await service.restorePerson(person.id);

    final result = await service.getPerson(person.id);

    expect(result, isNotNull);
    expect(result!.isDeleted, isFalse);
  });
}