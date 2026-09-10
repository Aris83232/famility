import '../../domain/entities/relationship_event.dart' as domain;
import '../../domain/repositories/relationship_event_repository.dart';
import '../database/app_database.dart' as db;
import '../models/relationship_event_mapper.dart';

class DriftRelationshipEventRepository
    implements RelationshipEventRepository {
  final db.AppDatabase database;

  DriftRelationshipEventRepository(this.database);

  @override
  Future<domain.RelationshipEvent?> getById(
    String eventId,
  ) async {
    final query = database.select(
      database.relationshipEvents,
    )..where(
        (event) => event.id.equals(eventId),
      );

    final row = await query.getSingleOrNull();

    return row?.toDomain();
  }

  @override
  Future<List<domain.RelationshipEvent>>
      getForRelationship(
    String relationshipId,
  ) async {
    final query = database.select(
      database.relationshipEvents,
    )..where(
        (event) =>
            event.relationshipId.equals(relationshipId),
      );

    final rows = await query.get();

    return rows.map((row) => row.toDomain()).toList();
  }

  @override
  Future<void> save(
    domain.RelationshipEvent event,
  ) async {
    await database
        .into(database.relationshipEvents)
        .insertOnConflictUpdate(
          event.toCompanion(),
        );
  }

  @override
  Future<void> delete(String eventId) async {
    await (database.delete(
      database.relationshipEvents,
    )..where(
        (event) => event.id.equals(eventId),
      ))
        .go();
  }
}