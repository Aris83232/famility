import 'package:flutter_test/flutter_test.dart';

import 'package:famility/data/database/app_database.dart';
import 'package:famility/data/repositories/drift_person_repository.dart';
import 'package:famility/domain/entities/person.dart';
import 'package:famility/domain/enums/gender.dart';

import '../database/test_database.dart';

void main() {
  late AppDatabase database;
  late DriftPersonRepository repository;

  setUp(() {
    database = createTestDatabase();
    repository = DriftPersonRepository(database);
  });

  tearDown(() async {
    await database.close();
  });

  test('saves and retrieves a person', () async {
    final now = DateTime(2026, 9, 10);

    final person = Person(
      id: 'person-1',
      familyId: 'family-1',
      firstName: 'Aris',
      middleName: 'Test',
      lastName: 'Person',
      displayName: 'Aris Person',
      gender: Gender.male,
      createdAt: now,
      updatedAt: now,
    );

    await repository.save(person);

    final result = await repository.getById('person-1');

    expect(result, person);
    expect(result?.firstName, 'Aris');
    expect(result?.lastName, 'Person');
  });

  test('retrieves people by family', () async {
    final now = DateTime(2026, 9, 10);

    final person1 = Person(
      id: 'person-2',
      familyId: 'family-1',
      firstName: 'Person',
      lastName: 'One',
      gender: Gender.unknown,
      createdAt: now,
      updatedAt: now,
    );

    final person2 = Person(
      id: 'person-3',
      familyId: 'family-1',
      firstName: 'Person',
      lastName: 'Two',
      gender: Gender.unknown,
      createdAt: now,
      updatedAt: now,
    );

    final person3 = Person(
      id: 'person-4',
      familyId: 'family-2',
      firstName: 'Other',
      lastName: 'Family',
      gender: Gender.unknown,
      createdAt: now,
      updatedAt: now,
    );

    await repository.save(person1);
    await repository.save(person2);
    await repository.save(person3);

    final familyPeople =
        await repository.getByFamilyId('family-1');

    expect(familyPeople.length, 2);
    expect(
      familyPeople.map((person) => person.id),
      containsAll(<String>[
        'person-2',
        'person-3',
      ]),
    );
  });

  test('hides soft-deleted people by default', () async {
    final now = DateTime(2026, 9, 10);

    final person = Person(
      id: 'person-5',
      familyId: 'family-3',
      firstName: 'Deleted',
      lastName: 'Person',
      gender: Gender.unknown,
      createdAt: now,
      updatedAt: now,
    );

    await repository.save(person);
    await repository.softDelete('person-5');

    expect(
      await repository.getById('person-5'),
      isNull,
    );

    final activePeople =
        await repository.getByFamilyId('family-3');

    expect(
      activePeople.any(
        (item) => item.id == 'person-5',
      ),
      isFalse,
    );

    expect(
      await repository.getById(
        'person-5',
        includeDeleted: true,
      ),
      isNotNull,
    );

    final allPeople = await repository.getByFamilyId(
      'family-3',
      includeDeleted: true,
    );

    expect(
      allPeople.any(
        (item) => item.id == 'person-5',
      ),
      isTrue,
    );
  });

  test('restores a soft-deleted person', () async {
    final now = DateTime(2026, 9, 10);

    final person = Person(
      id: 'person-6',
      familyId: 'family-4',
      firstName: 'Restorable',
      lastName: 'Person',
      gender: Gender.unknown,
      createdAt: now,
      updatedAt: now,
    );

    await repository.save(person);
    await repository.softDelete('person-6');

    expect(
      await repository.getById('person-6'),
      isNull,
    );

    await repository.restore('person-6');

    final restored = await repository.getById('person-6');

    expect(restored, isNotNull);
    expect(restored!.deletedAt, isNull);
  });

  test('updates an existing person', () async {
    final now = DateTime(2026, 9, 10);

    final original = Person(
      id: 'person-7',
      familyId: 'family-5',
      firstName: 'Original',
      lastName: 'Name',
      gender: Gender.unknown,
      createdAt: now,
      updatedAt: now,
    );

    await repository.save(original);

    final updated = original.copyWith(
      firstName: 'Updated',
      updatedAt: now.add(
        const Duration(minutes: 5),
      ),
    );

    await repository.save(updated);

    final result = await repository.getById('person-7');

    expect(result?.firstName, 'Updated');
    expect(result?.updatedAt, updated.updatedAt);
  });
}