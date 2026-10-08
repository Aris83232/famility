import '../enums/confidence.dart';
import '../enums/parent_relationship_type.dart';
import '../enums/parent_role.dart';

class ParentRelationship {
  final String id;
  final String familyId;

  final String parentId;
  final String childId;

  final ParentRelationshipType type;
  final ParentRole role;
  final Confidence confidence;

  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  const ParentRelationship({
    required this.id,
    required this.familyId,
    required this.parentId,
    required this.childId,
    this.type = ParentRelationshipType.unknown,
    this.role = ParentRole.unspecified,
    this.confidence = Confidence.unknown,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  bool get isDeleted => deletedAt != null;

  @override
  bool operator ==(Object other) {
    return other is ParentRelationship && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
