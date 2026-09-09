import 'relationship_path_step.dart';

class RelationshipPath {
  final String startPersonId;
  final String endPersonId;

  final List<RelationshipPathStep> steps;

  RelationshipPath({
    required this.startPersonId,
    required this.endPersonId,
    required List<RelationshipPathStep> steps,
  }) : steps = List.unmodifiable(steps);

  int get length => steps.length;

  bool get isDirect => steps.length == 1;

  bool get isEmpty => steps.isEmpty;

  List<String> get personIds {
    final ids = <String>[startPersonId];

    for (final step in steps) {
      ids.add(step.toPersonId);
    }

    return List.unmodifiable(ids);
  }

  bool containsPerson(String personId) {
    return personIds.contains(personId);
  }

  bool containsStepType(RelationshipPathStepType type) {
    return steps.any((step) => step.type == type);
  }

  @override
  bool operator ==(Object other) {
    return other is RelationshipPath &&
        other.startPersonId == startPersonId &&
        other.endPersonId == endPersonId &&
        _listEquals(other.steps, steps);
  }

  @override
  int get hashCode => Object.hash(
        startPersonId,
        endPersonId,
        Object.hashAll(steps),
      );

  @override
  String toString() {
    return 'RelationshipPath('
        '$startPersonId -> $endPersonId, '
        'steps: ${steps.length}'
        ')';
  }

  static bool _listEquals<T>(List<T> first, List<T> second) {
    if (first.length != second.length) {
      return false;
    }

    for (var i = 0; i < first.length; i++) {
      if (first[i] != second[i]) {
        return false;
      }
    }

    return true;
  }
}