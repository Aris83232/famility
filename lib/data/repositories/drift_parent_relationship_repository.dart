import 'package:drift/drift.dart';

import '../../domain/entities/parent_relationship.dart' as domain;
import '../../domain/repositories/parent_relationship_repository.dart';
import '../database/app_database.dart' as db;
import '../models/parent_relationship_mapper.dart';

class DriftParentRelationshipRepository
    implements ParentRelationshipRepository {
  final db.AppDatabase database;

  DriftParentRelationshipRepository(this.database);

  @override
  Future<domain.ParentRelationship?> getById(
    String relationshipId, {
    bool includeDeleted = false,
  }) async {
    final query = database.select(
      database.parentRelationships,
    )..where(
        (relationship) =>
            relationship.id.equals(relationshipId),
      );

    if (!includeDeleted) {
      query.where(
        (relationship) => relationship.deletedAt.isNull(),
      );
    }

    final row = await query.getSingleOrNull();

    return row?.toDomain();
  }

  @override
  Future<List<domain.ParentRelationship>> getByFamilyId(
    String familyId, {
    bool includeDeleted = false,
  }) async {
    final query = database.select(
      database.parentRelationships,
    )..where(
        (relationship) =>
            relationship.familyId.equals(familyId),
      );

    if (!includeDeleted) {
      query.where(
        (relationship) => relationship.deletedAt.isNull(),
      );
    }

    final rows = await query.get();

    return rows.map((row) => row.toDomain()).toList();
  }

  @override
  Future<List<domain.ParentRelationship>> getForPerson(
    String personId, {
    bool includeDeleted = false,
  }) async {
    final query = database.select(
      database.parentRelationships,
    )..where(
        (relationship) =>
            relationship.parentId.equals(personId) |
            relationship.childId.equals(personId),
      );

    if (!includeDeleted) {
      query.where(
        (relationship) => relationship.deletedAt.isNull(),
      );
    }

    final rows = await query.get();

    return rows.map((row) => row.toDomain()).toList();
  }

  @override
  Future<void> save(
    domain.ParentRelationship relationship,
  ) async {
    await database
        .into(database.parentRelationships)
        .insertOnConflictUpdate(
          relationship.toCompanion(),
        );
  }

  @override
  Future<void> softDelete(
    String relationshipId,
  ) async {
    final now = DateTime.now();

    await (database.update(
      database.parentRelationships,
    )..where(
        (relationship) =>
            relationship.id.equals(relationshipId),
      ))
        .write(
      db.ParentRelationshipsCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
      ),
    );
  }

  @override
  Future<void> restore(
    String relationshipId,
  ) async {
    await (database.update(
      database.parentRelationships,
    )..where(
        (relationship) =>
            relationship.id.equals(relationshipId),
      ))
        .write(
      db.ParentRelationshipsCompanion(
        deletedAt: const Value(null),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }
}