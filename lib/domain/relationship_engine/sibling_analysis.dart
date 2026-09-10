import '../entities/family_graph.dart';
import '../enums/parent_relationship_type.dart';

enum SiblingType {
  full,
  half,
}

class SiblingAnalysis {
  final SiblingType type;
  final List<String> sharedBiologicalParentIds;

  const SiblingAnalysis({
    required this.type,
    required this.sharedBiologicalParentIds,
  });

  bool get isFullSibling => type == SiblingType.full;

  bool get isHalfSibling => type == SiblingType.half;

  int get sharedParentCount => sharedBiologicalParentIds.length;

  @override
  bool operator ==(Object other) {
    return other is SiblingAnalysis &&
        other.type == type &&
        _sameIds(
          other.sharedBiologicalParentIds,
          sharedBiologicalParentIds,
        );
  }

  @override
  int get hashCode => Object.hash(
        type,
        Object.hashAll(sharedBiologicalParentIds),
      );

  @override
  String toString() {
    return 'SiblingAnalysis('
        'type: $type, '
        'sharedBiologicalParentIds: $sharedBiologicalParentIds)';
  }

  static bool _sameIds(List<String> a, List<String> b) {
    if (a.length != b.length) {
      return false;
    }

    final aSet = a.toSet();
    final bSet = b.toSet();

    return aSet.length == bSet.length && aSet.containsAll(bSet);
  }
}

class SiblingAnalyzer {
  SiblingAnalysis? analyze({
    required FamilyGraph graph,
    required String personAId,
    required String personBId,
  }) {
    if (personAId == personBId) {
      return null;
    }

    if (!graph.containsPerson(personAId) ||
        !graph.containsPerson(personBId)) {
      return null;
    }

    final biologicalParentsA = _biologicalParentIds(
      graph,
      personAId,
    );

    final biologicalParentsB = _biologicalParentIds(
      graph,
      personBId,
    );

    final sharedParents = biologicalParentsA
        .intersection(biologicalParentsB)
        .toList();

    if (sharedParents.isEmpty) {
      return null;
    }

    sharedParents.sort();

    final type = sharedParents.length >= 2
        ? SiblingType.full
        : SiblingType.half;

    return SiblingAnalysis(
      type: type,
      sharedBiologicalParentIds: List.unmodifiable(sharedParents),
    );
  }

  Set<String> _biologicalParentIds(
    FamilyGraph graph,
    String personId,
  ) {
    return graph
        .parentsOf(personId)
        .where(
          (relationship) =>
              relationship.type ==
              ParentRelationshipType.biological,
        )
        .map((relationship) => relationship.parentId)
        .toSet();
  }
}