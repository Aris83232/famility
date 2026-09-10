import 'package:drift/drift.dart';

import '../../domain/entities/person.dart' as domain;
import '../../domain/repositories/person_repository.dart';
import '../database/app_database.dart' as db;
import '../models/person_mapper.dart';

class DriftPersonRepository implements PersonRepository {
  final db.AppDatabase database;

  DriftPersonRepository(this.database);

  @override
  Future<domain.Person?> getById(
    String personId, {
    bool includeDeleted = false,
  }) async {
    final query = database.select(database.people)
      ..where((person) => person.id.equals(personId));

    if (!includeDeleted) {
      query.where((person) => person.deletedAt.isNull());
    }

    final row = await query.getSingleOrNull();

    return row?.toDomain();
  }

  @override
  Future<List<domain.Person>> getByFamilyId(
    String familyId, {
    bool includeDeleted = false,
  }) async {
    final query = database.select(database.people)
      ..where((person) => person.familyId.equals(familyId));

    if (!includeDeleted) {
      query.where((person) => person.deletedAt.isNull());
    }

    final rows = await query.get();

    return rows.map((row) => row.toDomain()).toList();
  }

  @override
  Future<void> save(domain.Person person) async {
    await database
        .into(database.people)
        .insertOnConflictUpdate(
          person.toCompanion(),
        );
  }

  @override
  Future<void> softDelete(String personId) async {
    final now = DateTime.now();

    await (database.update(database.people)
          ..where((person) => person.id.equals(personId)))
        .write(
      db.PeopleCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
      ),
    );
  }

  @override
  Future<void> restore(String personId) async {
    await (database.update(database.people)
          ..where((person) => person.id.equals(personId)))
        .write(
      db.PeopleCompanion(
        deletedAt: const Value(null),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }
}