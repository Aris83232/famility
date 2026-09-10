import 'package:drift/drift.dart';

import '../../domain/entities/partner_relationship.dart' as domain;
import '../../domain/repositories/partner_relationship_repository.dart';
import '../database/app_database.dart' as db;
import '../models/partner_relationship_mapper.dart';

class DriftPartnerRelationshipRepository
    implements PartnerRelationshipRepository {
  final db.AppDatabase database;

  DriftPartnerRelationshipRepository(this.database);

  @override
  Future<domain.PartnerRelationship?> getById(
    String relationshipId, {
    bool includeDeleted = false,
  }) async {
    final query = database.select(
      database.partnerRelationships,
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
  Future<List<domain.PartnerRelationship>> getByFamilyId(
    String familyId, {
    bool includeDeleted = false,
  }) async {
    final query = database.select(
      database.partnerRelationships,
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
  Future<List<domain.PartnerRelationship>> getForPerson(
    String personId, {
    bool includeDeleted = false,
  }) async {
    final query = database.select(
      database.partnerRelationships,
    )..where(
        (relationship) =>
            relationship.personAId.equals(personId) |
            relationship.personBId.equals(personId),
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
    domain.PartnerRelationship relationship,
  ) async {
    await database
        .into(database.partnerRelationships)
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
      database.partnerRelationships,
    )..where(
        (relationship) =>
            relationship.id.equals(relationshipId),
      ))
        .write(
      db.PartnerRelationshipsCompanion(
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
      database.partnerRelationships,
    )..where(
        (relationship) =>
            relationship.id.equals(relationshipId),
      ))
        .write(
      db.PartnerRelationshipsCompanion(
        deletedAt: const Value(null),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }
}