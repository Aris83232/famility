import '../entities/parent_relationship.dart';

abstract interface class ParentRelationshipRepository {
  Future<ParentRelationship?> getById(
    String relationshipId, {
    bool includeDeleted = false,
  });

  Future<List<ParentRelationship>> getByFamilyId(
    String familyId, {
    bool includeDeleted = false,
  });

  Future<List<ParentRelationship>> getForPerson(
    String personId, {
    bool includeDeleted = false,
  });

  Future<void> save(ParentRelationship relationship);

  Future<void> softDelete(String relationshipId);

  Future<void> restore(String relationshipId);
}
