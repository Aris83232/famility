import '../../domain/entities/parent_relationship.dart';
import '../services/parent_relationship_service.dart';

class GetParentRelationships {
  final ParentRelationshipService service;

  GetParentRelationships(this.service);

  Future<List<ParentRelationship>> execute(
    String personId, {
    bool includeDeleted = false,
  }) {
    return service.getPersonRelationships(
      personId,
      includeDeleted: includeDeleted,
    );
  }
}
