import '../services/partner_relationship_service.dart';

class DeletePartnerRelationship {
  final PartnerRelationshipService service;

  DeletePartnerRelationship(this.service);

  Future<void> execute(String relationshipId) {
    return service.deleteRelationship(relationshipId);
  }
}
