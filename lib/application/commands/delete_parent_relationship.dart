import '../services/parent_relationship_service.dart';

class DeleteParentRelationship {
  final ParentRelationshipService service;

  DeleteParentRelationship(this.service);

  Future<void> execute(String relationshipId) {
    return service.deleteRelationship(relationshipId);
  }
}
