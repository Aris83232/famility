import '../../domain/entities/person.dart';
import '../../domain/repositories/person_repository.dart';

class PersonService {
  final PersonRepository repository;

  PersonService(this.repository);

  Future<Person?> getPerson(
    String personId, {
    bool includeDeleted = false,
  }) {
    return repository.getById(
      personId,
      includeDeleted: includeDeleted,
    );
  }

  Future<List<Person>> getPeople(
    String familyId, {
    bool includeDeleted = false,
  }) {
    return repository.getByFamilyId(
      familyId,
      includeDeleted: includeDeleted,
    );
  }

  Future<void> savePerson(Person person) {
    return repository.save(person);
  }

  Future<void> deletePerson(String personId) {
    return repository.softDelete(personId);
  }

  Future<void> restorePerson(String personId) {
    return repository.restore(personId);
  }
}