import '../../core/result/validation_result.dart';
import '../../domain/entities/partner_relationship.dart';
import '../services/partner_relationship_service.dart';

class UpdatePartnerRelationship {
  final PartnerRelationshipService service;

  UpdatePartnerRelationship(this.service);

  Future<ValidationResult> execute(
    PartnerRelationship relationship,
  ) async {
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
