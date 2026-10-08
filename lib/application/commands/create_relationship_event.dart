import '../../domain/entities/relationship_event.dart';
import '../services/relationship_event_service.dart';

class CreateRelationshipEvent {
  final RelationshipEventService service;

  const CreateRelationshipEvent(this.service);

  Future<void> execute(RelationshipEvent event) {
    return service.createEvent(event);
  }
}
