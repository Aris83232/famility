import '../../core/result/validation_result.dart';
import '../../domain/entities/person.dart';
import '../../domain/repositories/person_repository.dart';
import '../../domain/services/person_validator.dart';

class PersonService {
  final PersonRepository repository;
  final PersonValidator validator;

  PersonService(this.repository, {this.validator = const PersonValidator()});

  Future<Person?> getPerson(String personId, {bool includeDeleted = false}) {
    return repository.getById(personId, includeDeleted: includeDeleted);
  }

  Future<List<Person>> getPeople(
    String familyId, {
    bool includeDeleted = false,
  }) {
    return repository.getByFamilyId(familyId, includeDeleted: includeDeleted);
  }

  Future<ValidationResult> validatePerson(Person person) async {
    return validator.validate(person);
  }

  Future<ValidationResult> savePerson(Person person) async {
    final validation = validator.validate(person);

    if (!validation.isValid) {
      return validation;
    }

    await repository.save(person);

    return validation;
  }

  Future<void> deletePerson(String personId) {
    return repository.softDelete(personId);
  }

  Future<void> restorePerson(String personId) {
    return repository.restore(personId);
  }
}
