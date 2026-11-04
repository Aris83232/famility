import '../../core/result/validation_result.dart';
import '../../domain/entities/parent_relationship.dart';
import '../../domain/enums/history_action.dart';
import '../../domain/enums/history_entity_type.dart';
import '../../domain/repositories/parent_relationship_repository.dart';
import '../../domain/repositories/person_repository.dart';
import '../../domain/services/relationship_validator.dart';
import 'activity_history_service.dart';

class ParentRelationshipService {
  final ParentRelationshipRepository relationshipRepository;
  final PersonRepository personRepository;
  final ActivityHistoryService? history;

  const ParentRelationshipService(
    this.relationshipRepository,
    this.personRepository, {
    this.history,
  });

  Future<List<ParentRelationship>> getFamilyRelationships(
    String familyId, {
    bool includeDeleted = false,
  }) {
    return relationshipRepository.getByFamilyId(
      familyId,
      includeDeleted: includeDeleted,
    );
  }

  Future<List<ParentRelationship>> getPersonRelationships(
    String personId, {
    bool includeDeleted = false,
  }) {
    return relationshipRepository.getForPerson(
      personId,
      includeDeleted: includeDeleted,
    );
  }

  Future<ParentRelationship?> getRelationship(
    String relationshipId, {
    bool includeDeleted = false,
  }) {
    return relationshipRepository.getById(
      relationshipId,
      includeDeleted: includeDeleted,
    );
  }

  Future<ValidationResult> saveRelationship(
    ParentRelationship relationship,
    List<ParentRelationship> existingRelationships, {
    String? excludeRelationshipId,
  }) async {
    final people = await personRepository.getByFamilyId(relationship.familyId);

    final validation = const RelationshipValidator().validateParentRelationship(
      proposed: relationship,
      people: people,
      parentRelationships: existingRelationships,
      excludeRelationshipId: excludeRelationshipId,
    );

    if (!validation.isValid) {
      return validation;
    }

    final existing = history == null
        ? null
        : await relationshipRepository.getById(
            relationship.id,
            includeDeleted: true,
          );

    await relationshipRepository.save(relationship);

    if (history != null) {
      await history!.record(
        id: 'history_${DateTime.now().microsecondsSinceEpoch}',
        familyId: relationship.familyId,
        action: existing == null
            ? HistoryAction.created
            : HistoryAction.updated,
        entityType: HistoryEntityType.parentRelationship,
        entityId: relationship.id,
        title: existing == null
            ? 'Parent relationship added'
            : 'Parent relationship updated',
        personId: relationship.parentId,
        relatedPersonId: relationship.childId,
      );
    }

    return validation;
  }

  Future<void> deleteRelationship(String relationshipId) async {
    final existing = history == null
        ? null
        : await relationshipRepository.getById(
            relationshipId,
            includeDeleted: true,
          );

    if (existing == null || existing.isDeleted) return;

    await relationshipRepository.softDelete(relationshipId);

    await history?.record(
      id: 'history_${DateTime.now().microsecondsSinceEpoch}',
      familyId: existing.familyId,
      action: HistoryAction.deleted,
      entityType: HistoryEntityType.parentRelationship,
      entityId: existing.id,
      title: 'Parent relationship deleted',
      personId: existing.parentId,
      relatedPersonId: existing.childId,
    );
  }

  Future<void> restoreRelationship(String relationshipId) async {
    final existing = history == null
        ? null
        : await relationshipRepository.getById(
            relationshipId,
            includeDeleted: true,
          );

    if (existing == null || !existing.isDeleted) return;

    await relationshipRepository.restore(relationshipId);

    await history?.record(
      id: 'history_${DateTime.now().microsecondsSinceEpoch}',
      familyId: existing.familyId,
      action: HistoryAction.restored,
      entityType: HistoryEntityType.parentRelationship,
      entityId: existing.id,
      title: 'Parent relationship restored',
      personId: existing.parentId,
      relatedPersonId: existing.childId,
    );
  }
}
