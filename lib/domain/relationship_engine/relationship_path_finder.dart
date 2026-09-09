import '../entities/family_graph.dart';
//import '../entities/parent_relationship.dart';
//import '../entities/partner_relationship.dart';
//import '../enums/parent_relationship_type.dart';
import 'relationship_path.dart';
import 'relationship_path_step.dart';

/// Finds valid paths between people in a FamilyGraph.
///
/// This class is deliberately concerned only with graph traversal.
/// It does not classify paths as "cousin", "uncle", "grandparent", etc.
class RelationshipPathFinder {
  const RelationshipPathFinder();

  /// Finds the shortest path between two people.
  ///
  /// Returns null when the people are not connected.
  RelationshipPath? findShortestPath({
    required FamilyGraph graph,
    required String startPersonId,
    required String endPersonId,
  }) {
    final paths = findPaths(
      graph: graph,
      startPersonId: startPersonId,
      endPersonId: endPersonId,
      maxPaths: 1,
    );

    return paths.isEmpty ? null : paths.first;
  }

  /// Finds up to [maxPaths] shortest meaningful paths.
  ///
  /// Paths are returned in increasing path length.
  ///
  /// This uses breadth-first search, making it appropriate for finding
  /// shortest paths in the unweighted family graph.
  List<RelationshipPath> findPaths({
    required FamilyGraph graph,
    required String startPersonId,
    required String endPersonId,
    int maxPaths = 10,
    int maxDepth = 50,
  }) {
    if (maxPaths <= 0 || maxDepth < 0) {
      return const [];
    }

    if (!graph.containsPerson(startPersonId) ||
        !graph.containsPerson(endPersonId)) {
      return const [];
    }

    if (startPersonId == endPersonId) {
      return [
        RelationshipPath(
          startPersonId: startPersonId,
          endPersonId: endPersonId,
          steps: const [],
        ),
      ];
    }

    final queue = <_PathState>[
      _PathState(
        personId: startPersonId,
        steps: const [],
        visited: {startPersonId},
      ),
    ];

    final results = <RelationshipPath>[];
    var shortestDepth = -1;

    while (queue.isNotEmpty) {
      final state = queue.removeAt(0);

      if (shortestDepth != -1 && state.steps.length > shortestDepth) {
        break;
      }

      if (state.steps.length >= maxDepth) {
        continue;
      }

      for (final edge in _neighbors(graph, state.personId)) {
        if (state.visited.contains(edge.personId)) {
          continue;
        }

        final newSteps = [
          ...state.steps,
          edge.step,
        ];

        if (edge.personId == endPersonId) {
          shortestDepth = newSteps.length;

          results.add(
            RelationshipPath(
              startPersonId: startPersonId,
              endPersonId: endPersonId,
              steps: newSteps,
            ),
          );

          if (results.length >= maxPaths) {
            return results;
          }

          continue;
        }

        final newVisited = {
          ...state.visited,
          edge.personId,
        };

        queue.add(
          _PathState(
            personId: edge.personId,
            steps: newSteps,
            visited: newVisited,
          ),
        );
      }
    }

    return results;
  }

  List<_GraphNeighbor> _neighbors(
    FamilyGraph graph,
    String personId,
  ) {
    final neighbors = <_GraphNeighbor>[];

    // Current person -> parent.
    for (final relationship in graph.parentsOf(personId)) {
      neighbors.add(
        _GraphNeighbor(
          personId: relationship.parentId,
          step: RelationshipPathStep(
            fromPersonId: personId,
            toPersonId: relationship.parentId,
            type: RelationshipPathStepType.parent,
            parentRelationshipType: relationship.type,
          ),
        ),
      );
    }

    // Current person -> child.
    for (final relationship in graph.childrenOf(personId)) {
      neighbors.add(
        _GraphNeighbor(
          personId: relationship.childId,
          step: RelationshipPathStep(
            fromPersonId: personId,
            toPersonId: relationship.childId,
            type: RelationshipPathStepType.child,
            parentRelationshipType: relationship.type,
          ),
        ),
      );
    }

    // Current person -> partner.
    for (final relationship in graph.partnersOf(personId)) {
      final partnerId = relationship.personAId == personId
          ? relationship.personBId
          : relationship.personAId;

      neighbors.add(
        _GraphNeighbor(
          personId: partnerId,
          step: RelationshipPathStep(
            fromPersonId: personId,
            toPersonId: partnerId,
            type: RelationshipPathStepType.partner,
          ),
        ),
      );
    }

    return neighbors;
  }
}

class _PathState {
  final String personId;
  final List<RelationshipPathStep> steps;
  final Set<String> visited;

  const _PathState({
    required this.personId,
    required this.steps,
    required this.visited,
  });
}

class _GraphNeighbor {
  final String personId;
  final RelationshipPathStep step;

  const _GraphNeighbor({
    required this.personId,
    required this.step,
  });
}