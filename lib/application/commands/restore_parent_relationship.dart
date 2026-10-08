import '../services/parent_relationship_service.dart';

class RestoreParentRelationship {
  final ParentRelationshipService service;

  RestoreParentRelationship(this.service);

  Future<void> execute(String relationshipId) {
    return service.restoreRelationship(relationshipId);
  }
}
