import '../../core/result/validation_result.dart';
import '../../domain/entities/parent_relationship.dart';
import '../../domain/repositories/parent_relationship_repository.dart';
import '../../domain/repositories/person_repository.dart';
import '../../domain/services/relationship_validator.dart';

class ParentRelationshipService {
  final ParentRelationshipRepository relationshipRepository;
  final PersonRepository personRepository;

  const ParentRelationshipService(
    this.relationshipRepository,
    this.personRepository,
  );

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

    await relationshipRepository.save(relationship);

    return validation;
  }

  Future<void> deleteRelationship(String relationshipId) {
    return relationshipRepository.softDelete(relationshipId);
  }

  Future<void> restoreRelationship(String relationshipId) {
    return relationshipRepository.restore(relationshipId);
  }
}
