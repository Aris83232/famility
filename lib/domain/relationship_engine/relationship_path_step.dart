import '../enums/parent_relationship_type.dart';

enum RelationshipPathStepType {
  parent,
  child,
  partner,
}

class RelationshipPathStep {
  final String fromPersonId;
  final String toPersonId;
  final RelationshipPathStepType type;

  /// Parent relationship subtype when this step represents
  /// a parent-child connection.
  final ParentRelationshipType? parentRelationshipType;

  const RelationshipPathStep({
    required this.fromPersonId,
    required this.toPersonId,
    required this.type,
    this.parentRelationshipType,
  });

  bool get isParentStep {
    return type == RelationshipPathStepType.parent;
  }

  bool get isChildStep {
    return type == RelationshipPathStepType.child;
  }

  bool get isPartnerStep {
    return type == RelationshipPathStepType.partner;
  }

  @override
  bool operator ==(Object other) {
    return other is RelationshipPathStep &&
        other.fromPersonId == fromPersonId &&
        other.toPersonId == toPersonId &&
        other.type == type &&
        other.parentRelationshipType == parentRelationshipType;
  }

  @override
  int get hashCode => Object.hash(
        fromPersonId,
        toPersonId,
        type,
        parentRelationshipType,
      );

  @override
  String toString() {
    return 'RelationshipPathStep('
        '$fromPersonId -> $toPersonId, '
        '$type, '
        '$parentRelationshipType'
        ')';
  }
}