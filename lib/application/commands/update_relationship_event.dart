import '../../domain/entities/relationship_event.dart';
import '../services/relationship_event_service.dart';

class UpdateRelationshipEvent {
  final RelationshipEventService service;

  const UpdateRelationshipEvent(this.service);

  Future<void> execute(RelationshipEvent event) {
    return service.updateEvent(event);
  }
}
