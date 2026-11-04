import '../entities/person_nickname.dart';

abstract interface class PersonNicknameRepository {
  Future<List<PersonNickname>> getForPerson(String personId);

  Future<List<PersonNickname>> getForPeople(Iterable<String> personIds);

  Future<PersonNickname?> getById(String nicknameId);

  Future<void> save(PersonNickname nickname);

  Future<void> delete(String nicknameId);

  Future<void> deleteForPerson(String personId);
}
