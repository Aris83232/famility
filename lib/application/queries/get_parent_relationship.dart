import '../../domain/entities/parent_relationship.dart';
import '../services/parent_relationship_service.dart';

class GetParentRelationship {
  final ParentRelationshipService service;

  GetParentRelationship(this.service);

  Future<ParentRelationship?> execute(
    String relationshipId, {
    bool includeDeleted = false,
  }) {
    return service.getRelationship(
      relationshipId,
      includeDeleted: includeDeleted,
    );
  }
}
