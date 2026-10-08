import '../../domain/entities/relationship_event.dart';
import '../../domain/repositories/relationship_event_repository.dart';

class RelationshipEventService {
  final RelationshipEventRepository eventRepository;

  const RelationshipEventService(this.eventRepository);

  Future<RelationshipEvent?> getEvent(String eventId) {
    return eventRepository.getById(eventId);
  }

  Future<List<RelationshipEvent>> getEventsForRelationship(
    String relationshipId,
  ) {
    return eventRepository.getForRelationship(relationshipId);
  }

  Future<void> createEvent(RelationshipEvent event) {
    return eventRepository.save(event);
  }

  Future<void> updateEvent(RelationshipEvent event) {
    return eventRepository.save(event);
  }

  Future<void> deleteEvent(String eventId) {
    return eventRepository.delete(eventId);
  }
}
