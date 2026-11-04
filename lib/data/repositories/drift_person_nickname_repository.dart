import '../../domain/entities/person_nickname.dart' as domain;
import '../../domain/repositories/person_nickname_repository.dart';
import '../database/app_database.dart' as db;
import '../models/person_nickname_mapper.dart';

class DriftPersonNicknameRepository implements PersonNicknameRepository {
  final db.AppDatabase database;

  DriftPersonNicknameRepository(this.database);

  @override
  Future<List<domain.PersonNickname>> getForPerson(String personId) async {
    final query = database.select(database.personNicknames)
      ..where((nickname) => nickname.personId.equals(personId));

    final rows = await query.get();
    return rows.map((row) => row.toDomain()).toList();
  }

  @override
  Future<List<domain.PersonNickname>> getForPeople(
    Iterable<String> personIds,
  ) async {
    final ids = personIds.toSet().toList();

    if (ids.isEmpty) {
      return [];
    }

    final query = database.select(database.personNicknames)
      ..where((nickname) => nickname.personId.isIn(ids));

    final rows = await query.get();
    return rows.map((row) => row.toDomain()).toList();
  }

  @override
  Future<domain.PersonNickname?> getById(String nicknameId) async {
    final query = database.select(database.personNicknames)
      ..where((nickname) => nickname.id.equals(nicknameId));

    final row = await query.getSingleOrNull();
    return row?.toDomain();
  }

  @override
  Future<void> save(domain.PersonNickname nickname) async {
    await database
        .into(database.personNicknames)
        .insertOnConflictUpdate(nickname.toCompanion());
  }

  @override
  Future<void> delete(String nicknameId) async {
    await (database.delete(
      database.personNicknames,
    )..where((nickname) => nickname.id.equals(nicknameId))).go();
  }

  @override
  Future<void> deleteForPerson(String personId) async {
    await (database.delete(
      database.personNicknames,
    )..where((nickname) => nickname.personId.equals(personId))).go();
  }
}
