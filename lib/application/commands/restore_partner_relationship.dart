import '../services/partner_relationship_service.dart';

class RestorePartnerRelationship {
  final PartnerRelationshipService service;

  RestorePartnerRelationship(this.service);

  Future<void> execute(String relationshipId) {
    return service.restoreRelationship(relationshipId);
  }
}
