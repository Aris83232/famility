import '../entities/parent_relationship.dart';
import '../entities/partner_relationship.dart';
import 'tree_point.dart';

enum TreeEdgeType { parentChild, partner }

class TreeEdge {
  final String id;

  final String sourcePersonId;
  final String targetPersonId;

  final TreeEdgeType type;

  final ParentRelationship? parentRelationship;
  final PartnerRelationship? partnerRelationship;

  final List<TreePoint> points;

  TreeEdge._({
    required this.id,
    required this.sourcePersonId,
    required this.targetPersonId,
    required this.type,
    this.parentRelationship,
    this.partnerRelationship,
    required List<TreePoint> points,
  }) : points = List.unmodifiable(points);

  factory TreeEdge.parentChild({
    required ParentRelationship relationship,
    List<TreePoint> points = const [],
  }) {
    return TreeEdge._(
      id: 'parent:${relationship.id}',
      sourcePersonId: relationship.parentId,
      targetPersonId: relationship.childId,
      type: TreeEdgeType.parentChild,
      parentRelationship: relationship,
      points: points,
    );
  }

  factory TreeEdge.partner({
    required PartnerRelationship relationship,
    List<TreePoint> points = const [],
  }) {
    return TreeEdge._(
      id: 'partner:${relationship.id}',
      sourcePersonId: relationship.personAId,
      targetPersonId: relationship.personBId,
      type: TreeEdgeType.partner,
      partnerRelationship: relationship,
      points: points,
    );
  }

  String get relationshipId {
    return parentRelationship?.id ?? partnerRelationship!.id;
  }

  bool get isParentChild => type == TreeEdgeType.parentChild;

  bool get isPartner => type == TreeEdgeType.partner;

  bool get isRouted => points.length >= 2;

  bool involvesPerson(String personId) {
    return sourcePersonId == personId || targetPersonId == personId;
  }

  TreeEdge withPoints(List<TreePoint> points) {
    return TreeEdge._(
      id: id,
      sourcePersonId: sourcePersonId,
      targetPersonId: targetPersonId,
      type: type,
      parentRelationship: parentRelationship,
      partnerRelationship: partnerRelationship,
      points: points,
    );
  }
}
