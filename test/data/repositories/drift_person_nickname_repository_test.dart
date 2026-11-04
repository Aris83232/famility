import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:famility/data/database/app_database.dart' hide PersonNickname;
import 'package:famility/data/repositories/drift_person_nickname_repository.dart';
import 'package:famility/domain/entities/person_nickname.dart';

void main() {
  late AppDatabase database;
  late DriftPersonNicknameRepository repository;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
    repository = DriftPersonNicknameRepository(database);
  });

  tearDown(() async {
    await database.close();
  });

  test('saves and retrieves nickname', () async {
    final now = DateTime.now();

    final nickname = PersonNickname(
      id: 'n1',
      personId: 'p1',
      nickname: 'Alex',
      createdAt: now,
      updatedAt: now,
    );

    await repository.save(nickname);

    expect(await repository.getById('n1'), nickname);
    expect(await repository.getForPerson('p1'), [nickname]);
  });

  test('updates existing nickname', () async {
    final now = DateTime.now();

    final nickname = PersonNickname(
      id: 'n1',
      personId: 'p1',
      nickname: 'Alex',
      createdAt: now,
      updatedAt: now,
    );

    await repository.save(nickname);
    await repository.save(nickname.copyWith(nickname: 'Alexander'));

    final result = await repository.getById('n1');

    expect(result?.nickname, 'Alexander');
  });

  test('deletes nickname', () async {
    final now = DateTime.now();

    await repository.save(
      PersonNickname(
        id: 'n1',
        personId: 'p1',
        nickname: 'Alex',
        createdAt: now,
        updatedAt: now,
      ),
    );

    await repository.delete('n1');

    expect(await repository.getById('n1'), isNull);
  });

  test('deletes all nicknames for one person only', () async {
    final now = DateTime.now();

    await repository.save(
      PersonNickname(
        id: 'n1',
        personId: 'p1',
        nickname: 'Alex',
        createdAt: now,
        updatedAt: now,
      ),
    );

    await repository.save(
      PersonNickname(
        id: 'n2',
        personId: 'p2',
        nickname: 'Sam',
        createdAt: now,
        updatedAt: now,
      ),
    );

    await repository.deleteForPerson('p1');

    expect(await repository.getForPerson('p1'), isEmpty);
    expect((await repository.getForPerson('p2')).length, 1);
  });

  test('gets nicknames for multiple people in one lookup', () async {
    final now = DateTime.now();

    await repository.save(
      PersonNickname(
        id: 'n1',
        personId: 'p1',
        nickname: 'Alex',
        createdAt: now,
        updatedAt: now,
      ),
    );

    await repository.save(
      PersonNickname(
        id: 'n2',
        personId: 'p2',
        nickname: 'Sam',
        createdAt: now,
        updatedAt: now,
      ),
    );

    await repository.save(
      PersonNickname(
        id: 'n3',
        personId: 'p3',
        nickname: 'Jordan',
        createdAt: now,
        updatedAt: now,
      ),
    );

    final result = await repository.getForPeople(['p1', 'p2']);

    expect(result.map((item) => item.nickname).toSet(), {'Alex', 'Sam'});
  });

  test('returns empty list when person ID collection is empty', () async {
    final result = await repository.getForPeople([]);

    expect(result, isEmpty);
  });
}
