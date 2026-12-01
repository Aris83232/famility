import 'dart:collection';

import '../entities/family_graph.dart';

class ConnectedComponentResolver {
  const ConnectedComponentResolver();

  List<List<String>> resolve(FamilyGraph graph) {
    final personIds = graph.activePeople.map((person) => person.id).toList()
      ..sort();

    final visited = <String>{};
    final components = <List<String>>[];

    for (final personId in personIds) {
      if (!visited.add(personId)) continue;

      final component = <String>[];
      final queue = Queue<String>()..add(personId);

      while (queue.isNotEmpty) {
        final currentId = queue.removeFirst();

        component.add(currentId);

        final neighbours = <String>{
          ...graph.parentPeopleOf(currentId).map((person) => person.id),
          ...graph.childPeopleOf(currentId).map((person) => person.id),
          ...graph.partnerPeopleOf(currentId).map((person) => person.id),
        }.toList()..sort();

        for (final neighbourId in neighbours) {
          if (!graph.containsPerson(neighbourId)) {
            continue;
          }

          if (visited.add(neighbourId)) {
            queue.add(neighbourId);
          }
        }
      }

      component.sort();

      components.add(List<String>.unmodifiable(component));
    }

    return List<List<String>>.unmodifiable(components);
  }
}
