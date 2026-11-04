import 'package:drift/drift.dart';

import '../database/app_database.dart' hide HistoryEntry;
import '../models/history_entry_mapper.dart';
import '../../domain/entities/history_entry.dart';
import '../../domain/repositories/history_repository.dart';

class DriftHistoryRepository implements HistoryRepository {
  final AppDatabase database;

  DriftHistoryRepository(this.database);

  @override
  Future<void> save(HistoryEntry entry) async {
    await database
        .into(database.historyEntries)
        .insertOnConflictUpdate(entry.toCompanion());
  }

  @override
  Future<HistoryEntry?> getById(String id) async {
    final query = database.select(database.historyEntries)
      ..where((entry) => entry.id.equals(id));

    final result = await query.getSingleOrNull();

    return result?.toDomain();
  }

  @override
  Future<List<HistoryEntry>> getForFamily(
    String familyId, {
    int limit = 100,
    int offset = 0,
  }) async {
    final query = database.select(database.historyEntries)
      ..where((entry) => entry.familyId.equals(familyId))
      ..orderBy([
        (entry) => OrderingTerm.desc(entry.createdAt),
        (entry) => OrderingTerm.desc(entry.id),
      ])
      ..limit(limit, offset: offset);

    final results = await query.get();

    return results.map((entry) => entry.toDomain()).toList();
  }

  @override
  Future<List<HistoryEntry>> getForPerson(
    String personId, {
    int limit = 100,
    int offset = 0,
  }) async {
    final query = database.select(database.historyEntries)
      ..where(
        (entry) =>
            entry.personId.equals(personId) |
            entry.relatedPersonId.equals(personId),
      )
      ..orderBy([
        (entry) => OrderingTerm.desc(entry.createdAt),
        (entry) => OrderingTerm.desc(entry.id),
      ])
      ..limit(limit, offset: offset);

    final results = await query.get();

    return results.map((entry) => entry.toDomain()).toList();
  }

  @override
  Future<void> delete(String id) async {
    await (database.delete(
      database.historyEntries,
    )..where((entry) => entry.id.equals(id))).go();
  }

  @override
  Future<void> clearForFamily(String familyId) async {
    await (database.delete(
      database.historyEntries,
    )..where((entry) => entry.familyId.equals(familyId))).go();
  }
}
