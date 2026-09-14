import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/services/person_validator.dart';

import '../commands/create_family.dart';
import '../commands/update_family.dart';
import '../commands/delete_family.dart';
import '../commands/restore_family.dart';

import '../commands/create_person.dart';
import '../commands/update_person.dart';
import '../commands/delete_person.dart';
import '../commands/restore_person.dart';

import '../queries/get_family.dart';
import '../queries/get_families.dart';
import '../queries/get_person.dart';
import '../queries/get_people.dart';

import '../services/family_service.dart';
import '../services/person_service.dart';

import 'repository_providers.dart';

final personValidatorProvider = Provider<PersonValidator>((ref) {
  return const PersonValidator();
});

final personServiceProvider = Provider<PersonService>((ref) {
  return PersonService(
    ref.watch(personRepositoryProvider),
    validator: ref.watch(personValidatorProvider),
  );
});

final familyServiceProvider = Provider<FamilyService>((ref) {
  return FamilyService(ref.watch(familyRepositoryProvider));
});

/// PERSON COMMANDS

final createPersonProvider = Provider<CreatePerson>((ref) {
  return CreatePerson(ref.watch(personServiceProvider));
});

final updatePersonProvider = Provider<UpdatePerson>((ref) {
  return UpdatePerson(ref.watch(personServiceProvider));
});

final deletePersonProvider = Provider<DeletePerson>((ref) {
  return DeletePerson(ref.watch(personServiceProvider));
});

final restorePersonProvider = Provider<RestorePerson>((ref) {
  return RestorePerson(ref.watch(personServiceProvider));
});

/// PERSON QUERIES

final getPersonProvider = Provider<GetPerson>((ref) {
  return GetPerson(ref.watch(personServiceProvider));
});

final getPeopleProvider = Provider<GetPeople>((ref) {
  return GetPeople(ref.watch(personServiceProvider));
});

/// FAMILY COMMANDS

final createFamilyProvider = Provider<CreateFamily>((ref) {
  return CreateFamily(ref.watch(familyServiceProvider));
});

final updateFamilyProvider = Provider<UpdateFamily>((ref) {
  return UpdateFamily(ref.watch(familyServiceProvider));
});

final deleteFamilyProvider = Provider<DeleteFamily>((ref) {
  return DeleteFamily(ref.watch(familyServiceProvider));
});

final restoreFamilyProvider = Provider<RestoreFamily>((ref) {
  return RestoreFamily(ref.watch(familyServiceProvider));
});

/// FAMILY QUERIES

final getFamilyProvider = Provider<GetFamily>((ref) {
  return GetFamily(ref.watch(familyServiceProvider));
});

final getFamiliesProvider = Provider<GetFamilies>((ref) {
  return GetFamilies(ref.watch(familyServiceProvider));
});
