import '../services/relationship_event_service.dart';

class DeleteRelationshipEvent {
  final RelationshipEventService service;

  const DeleteRelationshipEvent(this.service);

  Future<void> execute(String eventId) {
    return service.deleteEvent(eventId);
  }
}
