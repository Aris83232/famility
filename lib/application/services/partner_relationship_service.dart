import '../../core/result/validation_result.dart';
import '../../domain/entities/partner_relationship.dart';
import '../../domain/enums/history_action.dart';
import '../../domain/enums/history_entity_type.dart';
import '../../domain/repositories/partner_relationship_repository.dart';
import '../../domain/repositories/person_repository.dart';
import '../../domain/services/relationship_validator.dart';
import 'activity_history_service.dart';

class PartnerRelationshipService {
  final PartnerRelationshipRepository relationshipRepository;
  final PersonRepository personRepository;
  final RelationshipValidator validator;
  final ActivityHistoryService? history;

  PartnerRelationshipService(
    this.relationshipRepository,
    this.personRepository, {
    required this.validator,
    this.history,
  });

  Future<List<PartnerRelationship>> getFamilyRelationships(
    String familyId, {
    bool includeDeleted = false,
  }) {
    return relationshipRepository.getByFamilyId(
      familyId,
      includeDeleted: includeDeleted,
    );
  }

  Future<List<PartnerRelationship>> getPersonRelationships(
    String personId, {
    bool includeDeleted = false,
  }) {
    return relationshipRepository.getForPerson(
      personId,
      includeDeleted: includeDeleted,
    );
  }

  Future<PartnerRelationship?> getRelationship(
    String relationshipId, {
    bool includeDeleted = false,
  }) {
    return relationshipRepository.getById(
      relationshipId,
      includeDeleted: includeDeleted,
    );
  }

  Future<ValidationResult> saveRelationship(
    PartnerRelationship relationship,
    List<PartnerRelationship> existingRelationships, {
    String? excludeRelationshipId,
  }) async {
    final people = await personRepository.getByFamilyId(relationship.familyId);

    final validation = validator.validatePartnerRelationship(
      proposed: relationship,
      people: people,
      partnerRelationships: existingRelationships,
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
        entityType: HistoryEntityType.partnerRelationship,
        entityId: relationship.id,
        title: existing == null
            ? 'Partner relationship added'
            : 'Partner relationship updated',
        personId: relationship.personAId,
        relatedPersonId: relationship.personBId,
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
      entityType: HistoryEntityType.partnerRelationship,
      entityId: existing.id,
      title: 'Partner relationship deleted',
      personId: existing.personAId,
      relatedPersonId: existing.personBId,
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
      entityType: HistoryEntityType.partnerRelationship,
      entityId: existing.id,
      title: 'Partner relationship restored',
      personId: existing.personAId,
      relatedPersonId: existing.personBId,
    );
  }
}
