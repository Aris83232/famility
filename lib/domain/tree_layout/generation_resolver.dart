import 'dart:collection';

import '../entities/family_graph.dart';
import 'generation_resolution.dart';

class GenerationResolver {
  const GenerationResolver();

  GenerationResolution resolve(FamilyGraph graph) {
    final personIds = graph.activePeople.map((person) => person.id).toList()
      ..sort();

    if (personIds.isEmpty) {
      return GenerationResolution.empty();
    }

    final generations = <String, int>{for (final id in personIds) id: 0};

    final children = <String, Set<String>>{
      for (final id in personIds) id: <String>{},
    };

    final parents = <String, Set<String>>{
      for (final id in personIds) id: <String>{},
    };

    final incoming = <String, int>{for (final id in personIds) id: 0};

    for (final id in personIds) {
      for (final relationship in graph.childrenOf(id)) {
        final childId = relationship.childId;

        if (!generations.containsKey(childId)) {
          continue;
        }

        if (children[id]!.add(childId)) {
          parents[childId]!.add(id);
          incoming[childId] = incoming[childId]! + 1;
        }
      }
    }

    final queue = Queue<String>();

    for (final id in personIds) {
      if (incoming[id] == 0) {
        queue.add(id);
      }
    }

    final processed = <String>{};

    while (queue.isNotEmpty) {
      final parentId = queue.removeFirst();

      processed.add(parentId);

      final childIds = children[parentId]!.toList()..sort();

      for (final childId in childIds) {
        final proposed = generations[parentId]! + 1;

        if (proposed > generations[childId]!) {
          generations[childId] = proposed;
        }

        incoming[childId] = incoming[childId]! - 1;

        if (incoming[childId] == 0) {
          queue.add(childId);
        }
      }
    }

    final unresolved = personIds.where((id) => !processed.contains(id)).toSet();

    _alignPartners(
      graph: graph,
      personIds: personIds,
      generations: generations,
      children: children,
      parents: parents,
      unresolved: unresolved,
    );

    return GenerationResolution(
      generations: generations,
      unresolvedPersonIds: unresolved,
    );
  }

  void _alignPartners({
    required FamilyGraph graph,
    required List<String> personIds,
    required Map<String, int> generations,
    required Map<String, Set<String>> children,
    required Map<String, Set<String>> parents,
    required Set<String> unresolved,
  }) {
    final partnerPairs = <(String, String)>[];

    for (final id in personIds) {
      if (unresolved.contains(id)) continue;

      final partnerIds =
          graph.partnerPeopleOf(id).map((person) => person.id).toSet().toList()
            ..sort();

      for (final partnerId in partnerIds) {
        if (id.compareTo(partnerId) >= 0 ||
            unresolved.contains(partnerId) ||
            !generations.containsKey(partnerId)) {
          continue;
        }

        partnerPairs.add((id, partnerId));
      }
    }

    bool changed;

    do {
      changed = false;

      for (final (firstId, secondId) in partnerPairs) {
        final firstGeneration = generations[firstId]!;
        final secondGeneration = generations[secondId]!;

        if (firstGeneration == secondGeneration) {
          continue;
        }

        final lowerId = firstGeneration < secondGeneration ? firstId : secondId;

        final targetGeneration = firstGeneration > secondGeneration
            ? firstGeneration
            : secondGeneration;

        if (_canMove(
          personId: lowerId,
          targetGeneration: targetGeneration,
          generations: generations,
          children: children,
          parents: parents,
        )) {
          generations[lowerId] = targetGeneration;
          changed = true;
        }
      }
    } while (changed);
  }

  bool _canMove({
    required String personId,
    required int targetGeneration,
    required Map<String, int> generations,
    required Map<String, Set<String>> children,
    required Map<String, Set<String>> parents,
  }) {
    if (targetGeneration <= generations[personId]!) {
      return false;
    }

    for (final parentId in parents[personId]!) {
      if (generations[parentId]! >= targetGeneration) {
        return false;
      }
    }

    for (final childId in children[personId]!) {
      if (generations[childId]! <= targetGeneration) {
        return false;
      }
    }

    return true;
  }
}
