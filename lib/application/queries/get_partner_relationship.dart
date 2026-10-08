import '../../domain/entities/partner_relationship.dart';
import '../services/partner_relationship_service.dart';

class GetPartnerRelationship {
  final PartnerRelationshipService service;

  GetPartnerRelationship(this.service);

  Future<PartnerRelationship?> execute(
    String relationshipId, {
    bool includeDeleted = false,
  }) {
    return service.getRelationship(
      relationshipId,
      includeDeleted: includeDeleted,
    );
  }
}
