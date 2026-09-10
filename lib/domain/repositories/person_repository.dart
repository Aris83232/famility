import '../entities/person.dart';

abstract interface class PersonRepository {
  Future<Person?> getById(
    String personId, {
    bool includeDeleted = false,
  });

  Future<List<Person>> getByFamilyId(
    String familyId, {
    bool includeDeleted = false,
  });

  Future<void> save(Person person);

  Future<void> softDelete(String personId);

  Future<void> restore(String personId);
}