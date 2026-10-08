import '../../domain/entities/partner_relationship.dart';
import '../services/partner_relationship_service.dart';

class GetPartnerRelationships {
  final PartnerRelationshipService service;

  GetPartnerRelationships(this.service);

  Future<List<PartnerRelationship>> execute(
    String personId, {
    bool includeDeleted = false,
  }) {
    return service.getPersonRelationships(
      personId,
      includeDeleted: includeDeleted,
    );
  }
}
