import 'package:flutter_test/flutter_test.dart';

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
    return people.values
        .where(
          (person) =>
              person.familyId == familyId &&
              (includeDeleted || !person.isDeleted),
        )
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

Person createValidPerson({String id = 'person-001'}) {
  final now = DateTime.utc(2026, 1, 1);

  return Person(
    id: id,
    familyId: 'family-001',
    firstName: 'John',
    lastName: 'Doe',
    displayName: 'John Doe',
    gender: Gender.male,
    createdAt: now,
    updatedAt: now,
  );
}

Person createPersonWithoutFamily() {
  final now = DateTime.utc(2026, 1, 1);

  return Person(
    id: 'person-invalid-family',
    familyId: '',
    firstName: 'John',
    lastName: 'Doe',
    displayName: 'John Doe',
    gender: Gender.male,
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

  test('savePerson saves a valid person', () async {
    final person = createValidPerson();

    final result = await service.savePerson(person);

    expect(result.isValid, isTrue);
    expect(result.errors, isEmpty);
    expect(repository.saveCalls, 1);
    expect(repository.people[person.id], person);
  });

  test('savePerson does not save a person without a family', () async {
    final person = createPersonWithoutFamily();

    final result = await service.savePerson(person);

    expect(result.isValid, isFalse);

    expect(
      result.errors.any((error) => error.code == 'family_id_required'),
      isTrue,
    );

    expect(repository.saveCalls, 0);
  });

  test('savePerson allows an unknown-person placeholder', () async {
    final person = createValidPerson().copyWith(
      firstName: null,
      middleName: null,
      lastName: null,
      displayName: null,
    );

    final result = await service.savePerson(person);

    expect(result.isValid, isTrue);
    expect(repository.saveCalls, 1);
  });

  test('validatePerson validates without saving', () async {
    final person = createPersonWithoutFamily();

    final result = await service.validatePerson(person);

    expect(result.isValid, isFalse);
    expect(repository.saveCalls, 0);
  });

  test('getPerson delegates to repository', () async {
    final person = createValidPerson();

    repository.people[person.id] = person;

    final result = await service.getPerson(person.id);

    expect(result, person);
  });

  test('getPeople delegates to repository', () async {
    final person1 = createValidPerson(id: 'person-001');

    final person2 = createValidPerson(id: 'person-002');

    repository.people[person1.id] = person1;
    repository.people[person2.id] = person2;

    final result = await service.getPeople('family-001');

    expect(result, hasLength(2));
    expect(result, contains(person1));
    expect(result, contains(person2));
  });

  test('deletePerson delegates to repository', () async {
    await service.deletePerson('person-001');

    expect(repository.deleteCalls, 1);
  });

  test('restorePerson delegates to repository', () async {
    await service.restorePerson('person-001');

    expect(repository.restoreCalls, 1);
  });
}
