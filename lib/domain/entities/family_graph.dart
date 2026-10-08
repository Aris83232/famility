import 'dart:collection';

import 'parent_relationship.dart';
import 'partner_relationship.dart';
import 'person.dart';

/// Immutable in-memory representation of one family's relationship graph.
///
/// The graph is derived from domain entities. It does not depend on Flutter,
/// SQLite, Drift, repositories, or UI.
///
/// People are nodes.
/// Parent-child and partner relationships are edges.
class FamilyGraph {
  final String familyId;

  final List<Person> people;
  final List<ParentRelationship> parentRelationships;
  final List<PartnerRelationship> partnerRelationships;

  late final UnmodifiableMapView<String, Person> _peopleById =
      UnmodifiableMapView<String, Person>({
        for (final person in people)
          if (!person.isDeleted && person.familyId == familyId)
            person.id: person,
      });

  late final Map<String, List<ParentRelationship>> _parentsByChild =
      _buildParentIndex();

  late final Map<String, List<ParentRelationship>> _childrenByParent =
      _buildChildrenIndex();

  late final Map<String, List<PartnerRelationship>> _partnersByPerson =
      _buildPartnerIndex();

  FamilyGraph({
    required this.familyId,
    required List<Person> people,
    required List<ParentRelationship> parentRelationships,
    required List<PartnerRelationship> partnerRelationships,
  }) : people = List.unmodifiable(people),
       parentRelationships = List.unmodifiable(parentRelationships),
       partnerRelationships = List.unmodifiable(partnerRelationships);

  /// Returns an active person by ID.
  Person? personById(String personId) {
    return _peopleById[personId];
  }

  /// Returns all active people belonging to this family.
  List<Person> get activePeople {
    return _peopleById.values.toList(growable: false);
  }

  /// Returns active parent relationships for a child.
  ///
  /// Direction:
  /// parent -> child
  List<ParentRelationship> parentsOf(String childId) {
    return _parentsByChild[childId] ?? const [];
  }

  /// Returns active child relationships for a parent.
  ///
  /// Direction:
  /// parent -> child
  List<ParentRelationship> childrenOf(String parentId) {
    return _childrenByParent[parentId] ?? const [];
  }

  /// Returns active partner relationships involving a person.
  List<PartnerRelationship> partnersOf(String personId) {
    return _partnersByPerson[personId] ?? const [];
  }

  /// Returns the actual parent people for a child.
  List<Person> parentPeopleOf(String childId) {
    return parentsOf(childId)
        .map((relationship) => personById(relationship.parentId))
        .whereType<Person>()
        .toList(growable: false);
  }

  /// Returns the actual child people for a parent.
  List<Person> childPeopleOf(String parentId) {
    return childrenOf(parentId)
        .map((relationship) => personById(relationship.childId))
        .whereType<Person>()
        .toList(growable: false);
  }

  /// Returns the actual partner people for a person.
  List<Person> partnerPeopleOf(String personId) {
    return partnersOf(personId)
        .map((relationship) {
          if (relationship.personAId == personId) {
            return personById(relationship.personBId);
          }

          return personById(relationship.personAId);
        })
        .whereType<Person>()
        .toList(growable: false);
  }

  /// Returns whether the graph contains an active person.
  bool containsPerson(String personId) {
    return _peopleById.containsKey(personId);
  }

  /// Returns whether two people have an active parent-child relationship.
  bool areParentAndChild(String parentId, String childId) {
    return parentsOf(childId)
        .any((relationship) => relationship.parentId == parentId);
  }

  /// Returns whether two people have an active partner relationship.
  bool arePartners(String firstPersonId, String secondPersonId) {
    return partnersOf(firstPersonId).any(
      (relationship) =>
          relationship.personAId == secondPersonId ||
          relationship.personBId == secondPersonId,
    );
  }

  Map<String, List<ParentRelationship>> _buildParentIndex() {
    final index = <String, List<ParentRelationship>>{};

    for (final relationship in parentRelationships) {
      if (relationship.isDeleted) {
        continue;
      }

      if (relationship.familyId != familyId) {
        continue;
      }

      if (!_peopleById.containsKey(relationship.parentId) ||
          !_peopleById.containsKey(relationship.childId)) {
        continue;
      }

      index
          .putIfAbsent(relationship.childId, () => <ParentRelationship>[])
          .add(relationship);
    }

    return Map.unmodifiable({
      for (final entry in index.entries)
        entry.key: List<ParentRelationship>.unmodifiable(entry.value),
    });
  }

  Map<String, List<ParentRelationship>> _buildChildrenIndex() {
    final index = <String, List<ParentRelationship>>{};

    for (final relationship in parentRelationships) {
      if (relationship.isDeleted) {
        continue;
      }

      if (relationship.familyId != familyId) {
        continue;
      }

      if (!_peopleById.containsKey(relationship.parentId) ||
          !_peopleById.containsKey(relationship.childId)) {
        continue;
      }

      index
          .putIfAbsent(relationship.parentId, () => <ParentRelationship>[])
          .add(relationship);
    }

    return Map.unmodifiable({
      for (final entry in index.entries)
        entry.key: List<ParentRelationship>.unmodifiable(entry.value),
    });
  }

  Map<String, List<PartnerRelationship>> _buildPartnerIndex() {
    final index = <String, List<PartnerRelationship>>{};

    for (final relationship in partnerRelationships) {
      if (relationship.isDeleted) {
        continue;
      }

      if (relationship.familyId != familyId) {
        continue;
      }

      if (!_peopleById.containsKey(relationship.personAId) ||
          !_peopleById.containsKey(relationship.personBId)) {
        continue;
      }

      index
          .putIfAbsent(relationship.personAId, () => <PartnerRelationship>[])
          .add(relationship);

      index
          .putIfAbsent(relationship.personBId, () => <PartnerRelationship>[])
          .add(relationship);
    }

    return Map.unmodifiable({
      for (final entry in index.entries)
        entry.key: List<PartnerRelationship>.unmodifiable(entry.value),
    });
  }
}
