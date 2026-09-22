import '../../core/result/validation_result.dart';
import '../../domain/entities/partner_relationship.dart';
import '../../domain/repositories/partner_relationship_repository.dart';
import '../../domain/repositories/person_repository.dart';
import '../../domain/services/relationship_validator.dart';

class PartnerRelationshipService {
  final PartnerRelationshipRepository relationshipRepository;
  final PersonRepository personRepository;
  final RelationshipValidator validator;

  PartnerRelationshipService(
    this.relationshipRepository,
    this.personRepository, {
    required this.validator,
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
    final people = await personRepository.getByFamilyId(
      relationship.familyId,
    );

    final validation = validator.validatePartnerRelationship(
      proposed: relationship,
      people: people,
      partnerRelationships: existingRelationships,
      excludeRelationshipId: excludeRelationshipId,
    );

    if (!validation.isValid) {
      return validation;
    }

    await relationshipRepository.save(relationship);

    return validation;
  }

  Future<void> deleteRelationship(
    String relationshipId,
  ) {
    return relationshipRepository.softDelete(relationshipId);
  }

  Future<void> restoreRelationship(
    String relationshipId,
  ) {
    return relationshipRepository.restore(relationshipId);
  }
}