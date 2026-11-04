import 'package:flutter_test/flutter_test.dart';

import 'package:famility/domain/entities/person_nickname.dart';
import 'package:famility/domain/repositories/person_nickname_repository.dart';
import 'package:famility/application/services/person_nickname_service.dart';

void main() {
  late _FakeNicknameRepository repository;
  late PersonNicknameService service;

  setUp(() {
    repository = _FakeNicknameRepository();
    service = PersonNicknameService(repository);
  });

  test('save trims nickname', () async {
    final now = DateTime.now();

    await service.save(
      PersonNickname(
        id: 'n1',
        personId: 'p1',
        nickname: '  Alex  ',
        createdAt: now,
        updatedAt: now,
      ),
    );

    expect(repository.items['n1']!.nickname, 'Alex');
  });

  test('save rejects empty nickname', () async {
    final now = DateTime.now();

    expect(
      () => service.save(
        PersonNickname(
          id: 'n1',
          personId: 'p1',
          nickname: '   ',
          createdAt: now,
          updatedAt: now,
        ),
      ),
      throwsArgumentError,
    );
  });

  test('replace removes blanks and case-insensitive duplicates', () async {
    await service.replaceForPerson('p1', [
      ' Alex ',
      'alex',
      '',
      '  ',
      'Alexander',
      'ALEXANDER',
    ]);

    final nicknames = await service.getForPerson('p1');

    expect(nicknames.map((item) => item.nickname).toList(), [
      'Alex',
      'Alexander',
    ]);
  });

  test('replace does not affect another person', () async {
    await service.replaceForPerson('p1', ['Alex']);
    await service.replaceForPerson('p2', ['Sam']);

    await service.replaceForPerson('p1', ['Alexander']);

    expect((await service.getForPerson('p1')).single.nickname, 'Alexander');
    expect((await service.getForPerson('p2')).single.nickname, 'Sam');
  });

  test('getForPeople retrieves nicknames for multiple people', () async {
    await service.replaceForPerson('p1', ['Alex', 'Alexander']);
    await service.replaceForPerson('p2', ['Sam']);
    await service.replaceForPerson('p3', ['Jordan']);

    final result = await service.getForPeople(['p1', 'p2']);

    expect(result.map((item) => item.nickname).toSet(), {
      'Alex',
      'Alexander',
      'Sam',
    });
  });
}

class _FakeNicknameRepository implements PersonNicknameRepository {
  final Map<String, PersonNickname> items = {};

  @override
  Future<List<PersonNickname>> getForPerson(String personId) async {
    return items.values.where((item) => item.personId == personId).toList();
  }

  @override
  Future<List<PersonNickname>> getForPeople(Iterable<String> personIds) async {
    final ids = personIds.toSet();

    return items.values.where((item) => ids.contains(item.personId)).toList();
  }

  @override
  Future<PersonNickname?> getById(String nicknameId) async {
    return items[nicknameId];
  }

  @override
  Future<void> save(PersonNickname nickname) async {
    items[nickname.id] = nickname;
  }

  @override
  Future<void> delete(String nicknameId) async {
    items.remove(nicknameId);
  }

  @override
  Future<void> deleteForPerson(String personId) async {
    items.removeWhere((_, item) => item.personId == personId);
  }
}
