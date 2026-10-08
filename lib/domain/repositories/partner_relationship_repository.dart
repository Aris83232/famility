import '../entities/partner_relationship.dart';

abstract interface class PartnerRelationshipRepository {
  Future<PartnerRelationship?> getById(
    String relationshipId, {
    bool includeDeleted = false,
  });

  Future<List<PartnerRelationship>> getByFamilyId(
    String familyId, {
    bool includeDeleted = false,
  });

  Future<List<PartnerRelationship>> getForPerson(
    String personId, {
    bool includeDeleted = false,
  });

  Future<void> save(PartnerRelationship relationship);

  Future<void> softDelete(String relationshipId);

  Future<void> restore(String relationshipId);
}
