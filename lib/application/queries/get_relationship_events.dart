import '../../domain/entities/relationship_event.dart';
import '../services/relationship_event_service.dart';

class GetRelationshipEvents {
  final RelationshipEventService service;

  const GetRelationshipEvents(this.service);

  Future<List<RelationshipEvent>> execute(String relationshipId) {
    return service.getEventsForRelationship(relationshipId);
  }
}
