import '../entities/family_graph.dart';
import 'common_ancestor.dart';

class CommonAncestorAnalyzer {
  List<CommonAncestor> findCommonAncestors({
    required FamilyGraph graph,
    required String personAId,
    required String personBId,
  }) {
    if (!graph.containsPerson(personAId) ||
        !graph.containsPerson(personBId)) {
      return const [];
    }

    if (personAId == personBId) {
      return const [];
    }

    final ancestorsA = _findAncestors(
      graph,
      personAId,
    );

    final ancestorsB = _findAncestors(
      graph,
      personBId,
    );

    final commonIds = ancestorsA.keys
        .where(ancestorsB.containsKey)
        .toList();

    final result = commonIds
        .map(
          (id) => CommonAncestor(
            personId: id,
            distanceFromA: ancestorsA[id]!,
            distanceFromB: ancestorsB[id]!,
          ),
        )
        .toList();

    result.sort(_compareAncestors);

    return List.unmodifiable(result);
  }

  Map<String, int> _findAncestors(
    FamilyGraph graph,
    String personId,
  ) {
    final distances = <String, int>{};
    final queue = <_AncestorState>[];

    for (final parent in graph.parentPeopleOf(personId)) {
      queue.add(
        _AncestorState(
          personId: parent.id,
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

      for (final parent in graph.parentPeopleOf(current.personId)) {
        queue.add(
          _AncestorState(
            personId: parent.id,
            distance: current.distance + 1,
          ),
        );
      }
    }

    return distances;
  }

  int _compareAncestors(
    CommonAncestor a,
    CommonAncestor b,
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