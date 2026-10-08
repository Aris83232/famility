import '../enums/confidence.dart';
import '../enums/partner_relationship_type.dart';

class PartnerRelationship {
  final String id;
  final String familyId;

  final String personAId;
  final String personBId;

  final PartnerRelationshipType type;
  final Confidence confidence;

  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  const PartnerRelationship({
    required this.id,
    required this.familyId,
    required this.personAId,
    required this.personBId,
    this.type = PartnerRelationshipType.unknown,
    this.confidence = Confidence.unknown,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  bool get isDeleted => deletedAt != null;

  @override
  bool operator ==(Object other) {
    return other is PartnerRelationship && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
