import '../entities/parent_relationship.dart';

class ParentalGroup {
  final List<String> parentIds;
  final List<String> childIds;

  final List<ParentRelationship> relationships;

  ParentalGroup({
    required List<String> parentIds,
    required List<String> childIds,
    required List<ParentRelationship> relationships,
  }) : parentIds = List.unmodifiable(parentIds),
       childIds = List.unmodifiable(childIds),
       relationships = List.unmodifiable(relationships);

  int get parentCount => parentIds.length;

  int get childCount => childIds.length;

  bool get isSingleParent => parentCount == 1;

  bool get isMultiParent => parentCount > 2;

  bool containsParent(String personId) {
    return parentIds.contains(personId);
  }

  bool containsChild(String personId) {
    return childIds.contains(personId);
  }

  List<ParentRelationship> relationshipsForChild(String childId) {
    return List.unmodifiable(
      relationships.where((relationship) => relationship.childId == childId),
    );
  }

  List<ParentRelationship> relationshipsForParent(String parentId) {
    return List.unmodifiable(
      relationships.where((relationship) => relationship.parentId == parentId),
    );
  }
}
