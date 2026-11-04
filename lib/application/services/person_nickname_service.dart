import '../../domain/entities/person_nickname.dart';
import '../../domain/enums/history_action.dart';
import '../../domain/enums/history_entity_type.dart';
import '../../domain/repositories/person_nickname_repository.dart';
import '../../domain/repositories/person_repository.dart';
import 'activity_history_service.dart';

class PersonNicknameService {
  final PersonNicknameRepository repository;
  final PersonRepository? personRepository;
  final ActivityHistoryService? history;

  const PersonNicknameService(
    this.repository, {
    this.personRepository,
    this.history,
  });

  Future<List<PersonNickname>> getForPerson(String personId) {
    return repository.getForPerson(personId);
  }

  Future<List<PersonNickname>> getForPeople(Iterable<String> personIds) {
    return repository.getForPeople(personIds);
  }

  Future<PersonNickname?> getById(String nicknameId) {
    return repository.getById(nicknameId);
  }

  Future<void> save(PersonNickname nickname) async {
    final value = nickname.nickname.trim();

    if (value.isEmpty) {
      throw ArgumentError('Nickname cannot be empty.');
    }

    final existing = history == null
        ? null
        : await repository.getById(nickname.id);

    final updatedNickname = nickname.copyWith(
      nickname: value,
      updatedAt: DateTime.now(),
    );

    await repository.save(updatedNickname);

    await _recordHistory(
      personId: nickname.personId,
      action: existing == null ? HistoryAction.created : HistoryAction.updated,
      title: existing == null ? 'Nickname added' : 'Nickname updated',
      description: value,
      entityId: nickname.id,
    );
  }

  Future<void> delete(String nicknameId) async {
    final existing = history == null
        ? null
        : await repository.getById(nicknameId);

    await repository.delete(nicknameId);

    if (existing != null) {
      await _recordHistory(
        personId: existing.personId,
        action: HistoryAction.deleted,
        title: 'Nickname deleted',
        description: existing.nickname,
        entityId: existing.id,
      );
    }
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

    final existing = await repository.getForPerson(personId);

    final existingNames = existing
        .map((item) => item.nickname.trim().toLowerCase())
        .toSet();

    final newNames = cleaned.map((item) => item.toLowerCase()).toSet();

    if (existingNames.length == newNames.length &&
        existingNames.containsAll(newNames)) {
      return;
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

    final HistoryAction action;

    if (existing.isEmpty) {
      action = HistoryAction.created;
    } else if (cleaned.isEmpty) {
      action = HistoryAction.deleted;
    } else {
      action = HistoryAction.updated;
    }

    await _recordHistory(
      personId: personId,
      action: action,
      title: cleaned.isEmpty
          ? 'Nicknames cleared'
          : existing.isEmpty
          ? 'Nicknames added'
          : 'Nicknames updated',
      description: cleaned.isEmpty ? null : cleaned.join(', '),
      entityId: personId,
    );
  }

  Future<void> _recordHistory({
    required String personId,
    required HistoryAction action,
    required String title,
    required String entityId,
    String? description,
  }) async {
    if (history == null || personRepository == null) {
      return;
    }

    final person = await personRepository!.getById(
      personId,
      includeDeleted: true,
    );

    if (person == null) {
      return;
    }

    await history!.record(
      id: 'history_${DateTime.now().microsecondsSinceEpoch}',
      familyId: person.familyId,
      action: action,
      entityType: HistoryEntityType.nickname,
      entityId: entityId,
      title: title,
      description: description,
      personId: personId,
    );
  }
}
