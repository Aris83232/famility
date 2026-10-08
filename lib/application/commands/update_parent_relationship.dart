import '../../core/result/validation_result.dart';
import '../../domain/entities/parent_relationship.dart';
import '../services/parent_relationship_service.dart';

class UpdateParentRelationship {
  final ParentRelationshipService service;

  UpdateParentRelationship(this.service);

  Future<ValidationResult> execute(ParentRelationship relationship) async {
    final existing = await service.getFamilyRelationships(
      relationship.familyId,
    );

    return service.saveRelationship(
      relationship,
      existing,
      excludeRelationshipId: relationship.id,
    );
  }
}
