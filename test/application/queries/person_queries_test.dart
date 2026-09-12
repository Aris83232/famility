import 'package:flutter_test/flutter_test.dart';

import 'package:famility/application/queries/get_people.dart';
import 'package:famility/application/queries/get_person.dart';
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

Person createPerson({String id = 'person-001'}) {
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

void main() {
  test('GetPerson returns a person', () async {
    final repository = FakePersonRepository();
    final person = createPerson();

    repository.people[person.id] = person;

    final service = PersonService(repository);
    final query = GetPerson(service);

    final result = await query.execute(person.id);

    expect(result, person);
  });

  test('GetPerson returns null when person does not exist', () async {
    final repository = FakePersonRepository();
    final service = PersonService(repository);
    final query = GetPerson(service);

    final result = await query.execute('missing-person');

    expect(result, isNull);
  });

  test('GetPeople returns people belonging to a family', () async {
    final repository = FakePersonRepository();

    final person1 = createPerson(id: 'person-001');
    final person2 = createPerson(id: 'person-002');

    repository.people[person1.id] = person1;
    repository.people[person2.id] = person2;

    final service = PersonService(repository);
    final query = GetPeople(service);

    final result = await query.execute('family-001');

    expect(result, hasLength(2));
    expect(result, contains(person1));
    expect(result, contains(person2));
  });

  test('GetPeople returns an empty list for an unknown family', () async {
    final repository = FakePersonRepository();
    final service = PersonService(repository);
    final query = GetPeople(service);

    final result = await query.execute('missing-family');

    expect(result, isEmpty);
  });
}
