import '../../domain/entities/relationship_event.dart';
import '../../domain/enums/history_action.dart';
import '../../domain/enums/history_entity_type.dart';
import '../../domain/repositories/parent_relationship_repository.dart';
import '../../domain/repositories/partner_relationship_repository.dart';
import '../../domain/repositories/relationship_event_repository.dart';
import 'activity_history_service.dart';

class RelationshipEventService {
  final RelationshipEventRepository eventRepository;
  final ParentRelationshipRepository? parentRepository;
  final PartnerRelationshipRepository? partnerRepository;
  final ActivityHistoryService? history;

  const RelationshipEventService(
    this.eventRepository, {
    this.parentRepository,
    this.partnerRepository,
    this.history,
  });

  Future<RelationshipEvent?> getEvent(String eventId) {
    return eventRepository.getById(eventId);
  }

  Future<List<RelationshipEvent>> getEventsForRelationship(
    String relationshipId,
  ) {
    return eventRepository.getForRelationship(relationshipId);
  }

  Future<void> createEvent(RelationshipEvent event) async {
    await eventRepository.save(event);

    await _recordHistory(
      event,
      HistoryAction.created,
      'created',
    );
  }

  Future<void> updateEvent(RelationshipEvent event) async {
    final existing = history == null
        ? null
        : await eventRepository.getById(event.id);

    await eventRepository.save(event);

    await _recordHistory(
      event,
      existing == null ? HistoryAction.created : HistoryAction.updated,
      existing == null ? 'created' : 'updated',
    );
  }

  Future<void> deleteEvent(String eventId) async {
    final existing = history == null
        ? null
        : await eventRepository.getById(eventId);

    await eventRepository.delete(eventId);

    if (existing != null) {
      await _recordHistory(
        existing,
        HistoryAction.deleted,
        'deleted',
      );
    }
  }

  Future<void> _recordHistory(
    RelationshipEvent event,
    HistoryAction action,
    String actionLabel,
  ) async {
    if (history == null) return;

    final context = await _getRelationshipContext(
      event.relationshipId,
    );

    if (context == null) return;

    await history!.record(
      id: 'history_${DateTime.now().microsecondsSinceEpoch}',
      familyId: context.familyId,
      action: action,
      entityType: HistoryEntityType.relationshipEvent,
      entityId: event.id,
      title: 'Relationship event ${event.type.name} $actionLabel',
      description: event.notes,
      personId: context.personId,
      relatedPersonId: context.relatedPersonId,
    );
  }

  Future<({String familyId, String personId, String relatedPersonId})?>
      _getRelationshipContext(String relationshipId) async {
    final parent = await parentRepository?.getById(
      relationshipId,
      includeDeleted: true,
    );

    if (parent != null) {
      return (
        familyId: parent.familyId,
        personId: parent.parentId,
        relatedPersonId: parent.childId,
      );
    }

    final partner = await partnerRepository?.getById(
      relationshipId,
      includeDeleted: true,
    );

    if (partner != null) {
      return (
        familyId: partner.familyId,
        personId: partner.personAId,
        relatedPersonId: partner.personBId,
      );
    }

    return null;
  }
}