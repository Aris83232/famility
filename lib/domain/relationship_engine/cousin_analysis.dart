import '../entities/family_graph.dart';
import '../enums/parent_relationship_type.dart';

class KinshipAncestor {
  final String personId;
  final int distanceFromA;
  final int distanceFromB;

  const KinshipAncestor({
    required this.personId,
    required this.distanceFromA,
    required this.distanceFromB,
  });

  int get totalDistance => distanceFromA + distanceFromB;

  int get cousinDegree {
    final minimumDistance =
        distanceFromA < distanceFromB ? distanceFromA : distanceFromB;

    return minimumDistance - 1;
  }

  int get removal {
    final difference = distanceFromA - distanceFromB;
    return difference.abs();
  }

  @override
  String toString() {
    return 'KinshipAncestor('
        'personId: $personId, '
        'distanceFromA: $distanceFromA, '
        'distanceFromB: $distanceFromB)';
  }
}

class CousinAnalyzer {
  List<KinshipAncestor> findCommonBiologicalAncestors({
    required FamilyGraph graph,
    required String personAId,
    required String personBId,
  }) {
    if (personAId == personBId) {
      return const [];
    }

    if (!graph.containsPerson(personAId) ||
        !graph.containsPerson(personBId)) {
      return const [];
    }

    final ancestorsA = _findBiologicalAncestors(
      graph,
      personAId,
    );

    final ancestorsB = _findBiologicalAncestors(
      graph,
      personBId,
    );

    final commonIds = ancestorsA.keys
        .where(ancestorsB.containsKey)
        .toList();

    final result = commonIds
        .map(
          (id) => KinshipAncestor(
            personId: id,
            distanceFromA: ancestorsA[id]!,
            distanceFromB: ancestorsB[id]!,
          ),
        )
        .toList();

    result.sort(_compareAncestors);

    return List.unmodifiable(result);
  }

  KinshipAncestor? findNearestCommonBiologicalAncestor({
    required FamilyGraph graph,
    required String personAId,
    required String personBId,
  }) {
    final ancestors = findCommonBiologicalAncestors(
      graph: graph,
      personAId: personAId,
      personBId: personBId,
    );

    if (ancestors.isEmpty) {
      return null;
    }

    return ancestors.first;
  }

  Map<String, int> _findBiologicalAncestors(
    FamilyGraph graph,
    String personId,
  ) {
    final distances = <String, int>{};
    final queue = <_AncestorState>[];

    for (final relationship in graph.parentsOf(personId)) {
      if (relationship.type !=
          ParentRelationshipType.biological) {
        continue;
      }

      queue.add(
        _AncestorState(
          personId: relationship.parentId,
          distance: 1,
        ),
      );
    }

    var index = 0;

    while (index < queue.length) {
      final current = queue[index++];

      final existingDistance = distances[current.personId];

      if (existingDistance != null &&
          existingDistance <= current.distance) {
        continue;
      }

      distances[current.personId] = current.distance;

      for (final relationship
          in graph.parentsOf(current.personId)) {
        if (relationship.type !=
            ParentRelationshipType.biological) {
          continue;
        }

        queue.add(
          _AncestorState(
            personId: relationship.parentId,
            distance: current.distance + 1,
          ),
        );
      }
    }

    return distances;
  }

  int _compareAncestors(
    KinshipAncestor a,
    KinshipAncestor b,
  ) {
    final totalComparison =
        a.totalDistance.compareTo(b.totalDistance);

    if (totalComparison != 0) {
      return totalComparison;
    }

    final aMax =
        a.distanceFromA > a.distanceFromB
            ? a.distanceFromA
            : a.distanceFromB;

    final bMax =
        b.distanceFromA > b.distanceFromB
            ? b.distanceFromA
            : b.distanceFromB;

    return aMax.compareTo(bMax);
  }
}

class _AncestorState {
  final String personId;
  final int distance;

  const _AncestorState({
    required this.personId,
    required this.distance,
  });
}