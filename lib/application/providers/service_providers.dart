import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/services/person_validator.dart';
import '../commands/create_person.dart';
import '../commands/delete_person.dart';
import '../commands/restore_person.dart';
import '../commands/update_person.dart';
import '../queries/get_people.dart';
import '../queries/get_person.dart';
import '../services/family_service.dart';
import '../services/person_service.dart';
import 'repository_providers.dart';

final personValidatorProvider = Provider<PersonValidator>((ref) {
  return const PersonValidator();
});

final personServiceProvider = Provider<PersonService>((ref) {
  final repository = ref.watch(personRepositoryProvider);
  final validator = ref.watch(personValidatorProvider);

  return PersonService(repository, validator: validator);
});

final familyServiceProvider = Provider<FamilyService>((ref) {
  final repository = ref.watch(familyRepositoryProvider);

  return FamilyService(repository);
});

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

final getPersonProvider = Provider<GetPerson>((ref) {
  return GetPerson(ref.watch(personServiceProvider));
});

final getPeopleProvider = Provider<GetPeople>((ref) {
  return GetPeople(ref.watch(personServiceProvider));
});
