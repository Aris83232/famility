import '../entities/relationship_event.dart';

abstract interface class RelationshipEventRepository {
  Future<RelationshipEvent?> getById(
    String eventId,
  );

  Future<List<RelationshipEvent>> getForRelationship(
    String relationshipId,
  );

  Future<void> save(
    RelationshipEvent event,
  );

  Future<void> delete(
    String eventId,
  );
}