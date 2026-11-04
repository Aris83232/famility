import '../../domain/entities/person_nickname.dart';
import '../../domain/repositories/person_nickname_repository.dart';

class PersonNicknameService {
  final PersonNicknameRepository repository;

  const PersonNicknameService(this.repository);

  Future<List<PersonNickname>> getForPerson(String personId) {
    return repository.getForPerson(personId);
  }

  Future<List<PersonNickname>> getForPeople(Iterable<String> personIds) {
    return repository.getForPeople(personIds);
  }

  Future<PersonNickname?> getById(String nicknameId) {
    return repository.getById(nicknameId);
  }

  Future<void> save(PersonNickname nickname) {
    final value = nickname.nickname.trim();

    if (value.isEmpty) {
      throw ArgumentError('Nickname cannot be empty.');
    }

    return repository.save(nickname.copyWith(nickname: value));
  }

  Future<void> delete(String nicknameId) {
    return repository.delete(nicknameId);
  }

  Future<void> replaceForPerson(String personId, List<String> nicknames) async {
    final cleaned = <String>[];
    final seen = <String>{};

    for (final value in nicknames) {
      final nickname = value.trim();

      if (nickname.isEmpty) {
        continue;
      }

      if (seen.add(nickname.toLowerCase())) {
        cleaned.add(nickname);
      }
    }

    await repository.deleteForPerson(personId);

    final now = DateTime.now();

    for (var index = 0; index < cleaned.length; index++) {
      final nickname = PersonNickname(
        id: '${personId}_nickname_${now.microsecondsSinceEpoch}_$index',
        personId: personId,
        nickname: cleaned[index],
        createdAt: now,
        updatedAt: now,
      );

      await repository.save(nickname);
    }
  }
}
