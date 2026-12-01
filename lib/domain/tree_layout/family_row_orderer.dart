import '../entities/family_graph.dart';
import 'parental_group.dart';
import 'partner_group.dart';

class FamilyRowOrderer {
  const FamilyRowOrderer();

  List<String> order({
    required FamilyGraph graph,
    required List<String> personIds,
    required Map<String, double> previousPositions,
    required List<PartnerGroup> partnerGroups,
    required List<ParentalGroup> parentalGroups,
  }) {
    final rowIds = personIds.toSet();
    final remaining = personIds.toSet();

    final partners = <String, Set<String>>{
      for (final id in rowIds) id: <String>{},
    };

    for (final group in partnerGroups) {
      final first = group.firstPersonId;
      final second = group.secondPersonId;

      if (rowIds.contains(first) && rowIds.contains(second)) {
        partners[first]!.add(second);
        partners[second]!.add(first);
      }
    }

    final parentalIndex = <String, ParentalGroup>{
      for (final group in parentalGroups)
        for (final childId in group.childIds) childId: group,
    };

    final scores = <String, double>{
      for (final id in rowIds)
        id: _parentPosition(graph, id, previousPositions),
    };

    final sorted = rowIds.toList()
      ..sort((a, b) => _compare(a, b, scores, parentalIndex));

    final ordered = <String>[];

    for (final id in sorted) {
      if (!remaining.remove(id)) continue;

      final chain = <String>[id];

      _extendChain(
        chain: chain,
        remaining: remaining,
        partners: partners,
        scores: scores,
        parentalIndex: parentalIndex,
        prepend: false,
      );

      _extendChain(
        chain: chain,
        remaining: remaining,
        partners: partners,
        scores: scores,
        parentalIndex: parentalIndex,
        prepend: true,
      );

      ordered.addAll(chain);
    }

    return List.unmodifiable(ordered);
  }

  void _extendChain({
    required List<String> chain,
    required Set<String> remaining,
    required Map<String, Set<String>> partners,
    required Map<String, double> scores,
    required Map<String, ParentalGroup> parentalIndex,
    required bool prepend,
  }) {
    while (true) {
      final endpoint = prepend ? chain.first : chain.last;

      final candidates = partners[endpoint]!.where(remaining.contains).toList();

      if (candidates.isEmpty) return;

      candidates.sort((a, b) {
        final degreeA = partners[a]!.where(remaining.contains).length;

        final degreeB = partners[b]!.where(remaining.contains).length;

        final comparison = degreeA.compareTo(degreeB);

        if (comparison != 0) return comparison;

        return _compare(a, b, scores, parentalIndex);
      });

      final selected = candidates.first;

      remaining.remove(selected);

      if (prepend) {
        chain.insert(0, selected);
      } else {
        chain.add(selected);
      }
    }
  }

  int _compare(
    String first,
    String second,
    Map<String, double> scores,
    Map<String, ParentalGroup> parentalIndex,
  ) {
    final scoreComparison = scores[first]!.compareTo(scores[second]!);

    if (scoreComparison != 0) {
      return scoreComparison;
    }

    final firstGroup = parentalIndex[first];
    final secondGroup = parentalIndex[second];

    if (firstGroup != null && secondGroup != null) {
      final groupComparison = _compareIds(
        firstGroup.parentIds,
        secondGroup.parentIds,
      );

      if (groupComparison != 0) {
        return groupComparison;
      }
    } else if (firstGroup != null) {
      return -1;
    } else if (secondGroup != null) {
      return 1;
    }

    return first.compareTo(second);
  }

  int _compareIds(List<String> first, List<String> second) {
    final count = first.length < second.length ? first.length : second.length;

    for (var i = 0; i < count; i++) {
      final comparison = first[i].compareTo(second[i]);

      if (comparison != 0) return comparison;
    }

    return first.length.compareTo(second.length);
  }

  double _parentPosition(
    FamilyGraph graph,
    String personId,
    Map<String, double> previousPositions,
  ) {
    final positions = graph
        .parentPeopleOf(personId)
        .map((person) => person.id)
        .toSet()
        .map((id) => previousPositions[id])
        .whereType<double>()
        .toList();

    if (positions.isEmpty) {
      return double.infinity;
    }

    final sum = positions.fold<double>(
      0,
      (total, position) => total + position,
    );

    return sum / positions.length;
  }
}
