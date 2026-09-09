import 'relationship_path.dart';

enum RelationshipResultType {
  direct,
  conventional,
  complex,
  unrelated,
}

class RelationshipResult {
  final String personAId;
  final String personBId;

  final RelationshipResultType type;

  /// Human-readable relationship name.
  ///
  /// Examples:
  /// - Parent
  /// - Child
  /// - Brother
  /// - Sister
  /// - Grandparent
  /// - Cousin
  /// - Complex relationship
  final String? relationshipName;

  /// Primary meaningful path between the two people.
  final RelationshipPath? primaryPath;

  /// Additional valid paths.
  final List<RelationshipPath> additionalPaths;

  const RelationshipResult({
    required this.personAId,
    required this.personBId,
    required this.type,
    this.relationshipName,
    this.primaryPath,
    this.additionalPaths = const [],
  });

  bool get isRelated {
    return type != RelationshipResultType.unrelated;
  }

  bool get hasPath {
    return primaryPath != null;
  }

  bool get hasAdditionalPaths {
    return additionalPaths.isNotEmpty;
  }

  int get pathCount {
    return (primaryPath == null ? 0 : 1) + additionalPaths.length;
  }

  List<RelationshipPath> get allPaths {
    return [
      ?primaryPath,
      ...additionalPaths,
    ];
  }

  @override
  bool operator ==(Object other) {
    return other is RelationshipResult &&
        other.personAId == personAId &&
        other.personBId == personBId &&
        other.type == type &&
        other.relationshipName == relationshipName &&
        other.primaryPath == primaryPath &&
        _listEquals(other.additionalPaths, additionalPaths);
  }

  @override
  int get hashCode => Object.hash(
        personAId,
        personBId,
        type,
        relationshipName,
        primaryPath,
        Object.hashAll(additionalPaths),
      );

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