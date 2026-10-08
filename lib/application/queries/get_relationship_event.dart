import '../../domain/entities/relationship_event.dart';
import '../services/relationship_event_service.dart';

class GetRelationshipEvent {
  final RelationshipEventService service;

  const GetRelationshipEvent(this.service);

  Future<RelationshipEvent?> execute(String eventId) {
    return service.getEvent(eventId);
  }
}
