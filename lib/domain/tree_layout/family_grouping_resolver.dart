import 'dart:convert';

import '../entities/family_graph.dart';
import '../entities/parent_relationship.dart';
import '../entities/partner_relationship.dart';
import 'parental_group.dart';
import 'partner_group.dart';

class FamilyGroupingResolver {
  const FamilyGroupingResolver();

  List<PartnerGroup> resolvePartnerGroups(FamilyGraph graph) {
    final groups = <String, List<PartnerRelationship>>{};

    final people = graph.activePeople.toList()
      ..sort((a, b) => a.id.compareTo(b.id));

    for (final person in people) {
      for (final relationship in graph.partnersOf(person.id)) {
        final first = relationship.personAId;
        final second = relationship.personBId;

        if (first == second) continue;

        final ids = [first, second]..sort();

        if (person.id != ids.first) continue;

        final key = jsonEncode(ids);

        groups.putIfAbsent(key, () => []).add(relationship);
      }
    }

    final keys = groups.keys.toList()..sort();

    return List.unmodifiable([
      for (final key in keys) _createPartnerGroup(groups[key]!),
    ]);
  }

  PartnerGroup _createPartnerGroup(List<PartnerRelationship> relationships) {
    final sorted = relationships.toList()..sort((a, b) => a.id.compareTo(b.id));

    final first = sorted.first;

    final ids = [first.personAId, first.personBId]..sort();

    return PartnerGroup(
      firstPersonId: ids.first,
      secondPersonId: ids.last,
      relationships: sorted,
    );
  }

  List<ParentalGroup> resolveParentalGroups(FamilyGraph graph) {
    final groups = <String, _ParentalGroupBuilder>{};

    final people = graph.activePeople.toList()
      ..sort((a, b) => a.id.compareTo(b.id));

    for (final person in people) {
      final relationships =
          graph
              .parentsOf(person.id)
              .where(
                (relationship) => relationship.parentId != relationship.childId,
              )
              .toList()
            ..sort((a, b) => a.id.compareTo(b.id));

      if (relationships.isEmpty) continue;

      final parentIds =
          relationships
              .map((relationship) => relationship.parentId)
              .toSet()
              .toList()
            ..sort();

      final key = jsonEncode(parentIds);

      final group = groups.putIfAbsent(
        key,
        () => _ParentalGroupBuilder(parentIds),
      );

      group.childIds.add(person.id);
      group.relationships.addAll(relationships);
    }

    final keys = groups.keys.toList()..sort();

    return List.unmodifiable([for (final key in keys) groups[key]!.build()]);
  }
}

class _ParentalGroupBuilder {
  final List<String> parentIds;

  final List<String> childIds = [];

  final List<ParentRelationship> relationships = [];

  _ParentalGroupBuilder(this.parentIds);

  ParentalGroup build() {
    childIds.sort();

    relationships.sort((a, b) => a.id.compareTo(b.id));

    return ParentalGroup(
      parentIds: parentIds,
      childIds: childIds,
      relationships: relationships,
    );
  }
}
