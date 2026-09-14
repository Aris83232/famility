import '../../core/result/validation_result.dart';
import '../../domain/entities/parent_relationship.dart';
import '../../domain/repositories/parent_relationship_repository.dart';
import '../../domain/repositories/person_repository.dart';
import '../../domain/services/relationship_validator.dart';

class ParentRelationshipService {
  final ParentRelationshipRepository repository;
  final PersonRepository personRepository;
  final RelationshipValidator validator;

  ParentRelationshipService(
    this.repository,
    this.personRepository, {
    this.validator = const RelationshipValidator(),
  });

  Future<ParentRelationship?> getRelationship(
    String relationshipId, {
    bool includeDeleted = false,
  }) {
    return repository.getById(
      relationshipId,
      includeDeleted: includeDeleted,
    );
  }

  Future<List<ParentRelationship>> getFamilyRelationships(
    String familyId, {
    bool includeDeleted = false,
  }) {
    return repository.getByFamilyId(
      familyId,
      includeDeleted: includeDeleted,
    );
  }

  Future<List<ParentRelationship>> getPersonRelationships(
    String personId, {
    bool includeDeleted = false,
  }) {
    return repository.getForPerson(
      personId,
      includeDeleted: includeDeleted,
    );
  }

  Future<ValidationResult> validateRelationship(
    ParentRelationship relationship,
    Iterable<ParentRelationship> existingRelationships,
  ) async {
    final people = await personRepository.getByFamilyId(
      relationship.familyId,
    );

    return validator.validateParentRelationship(
      proposed: relationship,
      people: people,
      parentRelationships: existingRelationships.toList(),
    );
  }

  Future<ValidationResult> saveRelationship(
    ParentRelationship relationship,
    Iterable<ParentRelationship> existingRelationships,
  ) async {
    final people = await personRepository.getByFamilyId(
      relationship.familyId,
    );

    final validation = validator.validateParentRelationship(
      proposed: relationship,
      people: people,
      parentRelationships: existingRelationships.toList(),
    );

    if (!validation.isValid) {
      return validation;
    }

    await repository.save(relationship);

    return validation;
  }

  Future<void> deleteRelationship(String relationshipId) {
    return repository.softDelete(relationshipId);
  }

  Future<void> restoreRelationship(String relationshipId) {
    return repository.restore(relationshipId);
  }
}