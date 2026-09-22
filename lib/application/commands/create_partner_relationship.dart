import '../../core/result/validation_result.dart';
import '../../domain/entities/partner_relationship.dart';
import '../services/partner_relationship_service.dart';

class CreatePartnerRelationship {
  final PartnerRelationshipService service;

  CreatePartnerRelationship(this.service);

  Future<ValidationResult> execute(
    PartnerRelationship relationship,
  ) async {
    final existing = await service.getFamilyRelationships(
      relationship.familyId,
    );

    return service.saveRelationship(
      relationship,
      existing,
    );
  }
}
