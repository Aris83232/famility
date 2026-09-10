import 'package:drift/drift.dart';

import '../../domain/entities/family.dart' as domain;
import '../../domain/repositories/family_repository.dart';
import '../database/app_database.dart' as db;
import '../models/family_mapper.dart';

class DriftFamilyRepository implements FamilyRepository {
  final db.AppDatabase database;

  DriftFamilyRepository(this.database);

  @override
  Future<domain.Family?> getById(
    String familyId, {
    bool includeDeleted = false,
  }) async {
    final query = database.select(database.families)
      ..where((family) => family.id.equals(familyId));

    if (!includeDeleted) {
      query.where((family) => family.deletedAt.isNull());
    }

    final row = await query.getSingleOrNull();

    return row?.toDomain();
  }

  @override
  Future<List<domain.Family>> getAll({
    bool includeDeleted = false,
  }) async {
    final query = database.select(database.families);

    if (!includeDeleted) {
      query.where((family) => family.deletedAt.isNull());
    }

    final rows = await query.get();

    return rows.map((row) => row.toDomain()).toList();
  }

  @override
  Future<void> save(domain.Family family) async {
    await database
        .into(database.families)
        .insertOnConflictUpdate(
          family.toCompanion(),
        );
  }

  @override
  Future<void> softDelete(String familyId) async {
    final now = DateTime.now();

    await (database.update(database.families)
          ..where((family) => family.id.equals(familyId)))
        .write(
      db.FamiliesCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
      ),
    );
  }

  @override
  Future<void> restore(String familyId) async {
    await (database.update(database.families)
          ..where((family) => family.id.equals(familyId)))
        .write(
      db.FamiliesCompanion(
        deletedAt: const Value(null),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }
}