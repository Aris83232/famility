import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:famility/application/commands/create_family.dart';
import 'package:famility/application/commands/delete_family.dart';
import 'package:famility/application/commands/restore_family.dart';
import 'package:famility/application/commands/update_family.dart';

import 'package:famility/application/commands/create_person.dart';
import 'package:famility/application/commands/delete_person.dart';
import 'package:famility/application/commands/restore_person.dart';
import 'package:famility/application/commands/update_person.dart';

import 'package:famility/application/queries/get_families.dart';
import 'package:famility/application/queries/get_family.dart';
import 'package:famility/application/queries/get_people.dart';
import 'package:famility/application/queries/get_person.dart';

import 'package:famility/application/providers/database_provider.dart';
import 'package:famility/application/providers/repository_providers.dart';
import 'package:famility/application/providers/service_providers.dart';

import 'package:famility/application/services/family_service.dart';
import 'package:famility/application/services/person_service.dart';

import 'package:famility/data/database/app_database.dart';
import 'package:famility/data/repositories/drift_family_repository.dart';
import 'package:famility/data/repositories/drift_person_repository.dart';

void main() {
  late ProviderContainer container;
  late AppDatabase database;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());

    container = ProviderContainer(
      overrides: [databaseProvider.overrideWithValue(database)],
    );
  });

  tearDown(() async {
    container.dispose();
    await database.close();
  });

  test('personRepositoryProvider creates a PersonRepository', () {
    final repository = container.read(personRepositoryProvider);

    expect(repository, isA<DriftPersonRepository>());
  });

  test('familyRepositoryProvider creates a FamilyRepository', () {
    final repository = container.read(familyRepositoryProvider);

    expect(repository, isA<DriftFamilyRepository>());
  });

  test('personServiceProvider creates a PersonService', () {
    final service = container.read(personServiceProvider);

    expect(service, isA<PersonService>());
  });

  test('familyServiceProvider creates a FamilyService', () {
    final service = container.read(familyServiceProvider);

    expect(service, isA<FamilyService>());
  });

  test('createPersonProvider creates CreatePerson command', () {
    final command = container.read(createPersonProvider);

    expect(command, isA<CreatePerson>());
  });

  test('updatePersonProvider creates UpdatePerson command', () {
    final command = container.read(updatePersonProvider);

    expect(command, isA<UpdatePerson>());
  });

  test('deletePersonProvider creates DeletePerson command', () {
    final command = container.read(deletePersonProvider);

    expect(command, isA<DeletePerson>());
  });

  test('restorePersonProvider creates RestorePerson command', () {
    final command = container.read(restorePersonProvider);

    expect(command, isA<RestorePerson>());
  });

  test('getPersonProvider creates GetPerson query', () {
    final query = container.read(getPersonProvider);

    expect(query, isA<GetPerson>());
  });

  test('getPeopleProvider creates GetPeople query', () {
    final query = container.read(getPeopleProvider);

    expect(query, isA<GetPeople>());
  });

  test('createFamilyProvider creates CreateFamily command', () {
    final command = container.read(createFamilyProvider);

    expect(command, isA<CreateFamily>());
  });

  test('updateFamilyProvider creates UpdateFamily command', () {
    final command = container.read(updateFamilyProvider);

    expect(command, isA<UpdateFamily>());
  });

  test('deleteFamilyProvider creates DeleteFamily command', () {
    final command = container.read(deleteFamilyProvider);

    expect(command, isA<DeleteFamily>());
  });

  test('restoreFamilyProvider creates RestoreFamily command', () {
    final command = container.read(restoreFamilyProvider);

    expect(command, isA<RestoreFamily>());
  });

  test('getFamilyProvider creates GetFamily query', () {
    final query = container.read(getFamilyProvider);

    expect(query, isA<GetFamily>());
  });

  test('getFamiliesProvider creates GetFamilies query', () {
    final query = container.read(getFamiliesProvider);

    expect(query, isA<GetFamilies>());
  });
}
