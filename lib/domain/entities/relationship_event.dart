import '../enums/confidence.dart';
import '../enums/relationship_event_type.dart';
import '../value_objects/family_date.dart';

class RelationshipEvent {
  final String id;
  final String relationshipId;

  final RelationshipEventType type;
  final FamilyDate? date;
  final Confidence confidence;

  final String? notes;

  final DateTime createdAt;
  final DateTime updatedAt;

  const RelationshipEvent({
    required this.id,
    required this.relationshipId,
    required this.type,
    this.date,
    this.confidence = Confidence.unknown,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  @override
  bool operator ==(Object other) {
    return other is RelationshipEvent && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
