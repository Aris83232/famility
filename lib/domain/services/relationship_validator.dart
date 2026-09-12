import '../entities/parent_relationship.dart';
import '../entities/partner_relationship.dart';
import '../entities/person.dart';
import '../enums/parent_relationship_type.dart';
import '../../core/result/validation_result.dart';

class RelationshipValidator {
  const RelationshipValidator();

  ValidationResult validateParentRelationship({
    required ParentRelationship proposed,
    required List<Person> people,
    required List<ParentRelationship> parentRelationships,
    String? excludeRelationshipId,
  }) {
    final errors = <ValidationError>[];
    final warnings = <ValidationError>[];

    final parent = _findPerson(proposed.parentId, people);
    final child = _findPerson(proposed.childId, people);

    if (parent == null) {
      errors.add(
        const ValidationError(
          code: 'parent_not_found',
          message: 'The parent person does not exist.',
        ),
      );
    }

    if (child == null) {
      errors.add(
        const ValidationError(
          code: 'child_not_found',
          message: 'The child person does not exist.',
        ),
      );
    }

    if (errors.isNotEmpty) {
      return ValidationResult(errors: errors, warnings: warnings);
    }

    if (proposed.parentId == proposed.childId) {
      errors.add(
        const ValidationError(
          code: 'self_parent',
          message: 'A person cannot be their own parent.',
        ),
      );
    }

    if (parent!.familyId != proposed.familyId ||
        child!.familyId != proposed.familyId) {
      errors.add(
        const ValidationError(
          code: 'family_mismatch',
          message:
              'All people in a relationship must belong to the same family.',
        ),
      );
    }

    final duplicate = parentRelationships.any(
      (relationship) =>
          !relationship.isDeleted &&
          relationship.id != excludeRelationshipId &&
          relationship.parentId == proposed.parentId &&
          relationship.childId == proposed.childId,
    );

    if (duplicate) {
      errors.add(
        const ValidationError(
          code: 'duplicate_parent_relationship',
          message: 'This parent-child relationship already exists.',
        ),
      );
    }

    if (proposed.type == ParentRelationshipType.biological) {
      final biologicalParentCount = parentRelationships
          .where(
            (relationship) =>
                !relationship.isDeleted &&
                relationship.id != excludeRelationshipId &&
                relationship.childId == proposed.childId &&
                relationship.type == ParentRelationshipType.biological,
          )
          .length;

      if (biologicalParentCount >= 2) {
        warnings.add(
          const ValidationError(
            code: 'more_than_two_biological_parents',
            message: 'This person already has two biological parents. Adding another is unusual but permitted.',
          ),
        );
      }
    }

    final relationshipsForCycleCheck = parentRelationships
        .where((relationship) => relationship.id != excludeRelationshipId)
        .toList();

    if (_createsCycle(
      parentId: proposed.parentId,
      childId: proposed.childId,
      relationships: relationshipsForCycleCheck,
    )) {
      errors.add(
        const ValidationError(
          code: 'parent_cycle',
          message: 'This relationship would create a circular ancestry chain.',
        ),
      );
    }

    return ValidationResult(errors: errors, warnings: warnings);
  }

  ValidationResult validatePartnerRelationship({
    required PartnerRelationship proposed,
    required List<Person> people,
    required List<PartnerRelationship> partnerRelationships,
    String? excludeRelationshipId,
  }) {
    final errors = <ValidationError>[];

    final personA = _findPerson(proposed.personAId, people);
    final personB = _findPerson(proposed.personBId, people);

    if (personA == null) {
      errors.add(
        const ValidationError(
          code: 'person_a_not_found',
          message: 'The first person does not exist.',
        ),
      );
    }

    if (personB == null) {
      errors.add(
        const ValidationError(
          code: 'person_b_not_found',
          message: 'The second person does not exist.',
        ),
      );
    }

    if (errors.isNotEmpty) {
      return ValidationResult(errors: errors);
    }

    if (proposed.personAId == proposed.personBId) {
      errors.add(
        const ValidationError(
          code: 'self_partner',
          message:
              'A person cannot have a partner relationship with themselves.',
        ),
      );
    }

    if (personA!.familyId != proposed.familyId ||
        personB!.familyId != proposed.familyId) {
      errors.add(
        const ValidationError(
          code: 'family_mismatch',
          message:
              'All people in a relationship must belong to the same family.',
        ),
      );
    }

    final duplicate = partnerRelationships.any(
      (relationship) =>
          !relationship.isDeleted &&
          relationship.id != excludeRelationshipId &&
          _samePair(
            relationship.personAId,
            relationship.personBId,
            proposed.personAId,
            proposed.personBId,
          ),
    );

    if (duplicate) {
      errors.add(
        const ValidationError(
          code: 'duplicate_partner_relationship',
          message: 'This partner relationship already exists.',
        ),
      );
    }

    return ValidationResult(errors: errors);
  }

  Person? _findPerson(String id, List<Person> people) {
    for (final person in people) {
      if (person.id == id && !person.isDeleted) {
        return person;
      }
    }

    return null;
  }

  bool _samePair(String firstA, String firstB, String secondA, String secondB) {
    return (firstA == secondA && firstB == secondB) ||
        (firstA == secondB && firstB == secondA);
  }

  bool _createsCycle({
    required String parentId,
    required String childId,
    required List<ParentRelationship> relationships,
  }) {
    final visited = <String>{};
    final stack = <String>[childId];

    while (stack.isNotEmpty) {
      final current = stack.removeLast();

      if (!visited.add(current)) {
        continue;
      }

      if (current == parentId) {
        return true;
      }

      for (final relationship in relationships) {
        if (relationship.isDeleted) {
          continue;
        }

        if (relationship.parentId == current) {
          stack.add(relationship.childId);
        }
      }
    }

    return false;
  }
}
