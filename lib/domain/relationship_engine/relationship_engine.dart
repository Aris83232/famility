import '../entities/family_graph.dart';
import 'relationship_category.dart';
import 'relationship_classification.dart';
import 'relationship_classifier.dart';
import 'relationship_path.dart';
import 'relationship_path_finder.dart';
import 'relationship_result.dart';

class RelationshipEngine {
  final RelationshipPathFinder pathFinder;
  final RelationshipClassifier classifier;

  RelationshipEngine({
    RelationshipPathFinder? pathFinder,
    RelationshipClassifier? classifier,
  })  : pathFinder = pathFinder ?? RelationshipPathFinder(),
        classifier = classifier ?? RelationshipClassifier();

  RelationshipResult findRelationship({
    required FamilyGraph graph,
    required String personAId,
    required String personBId,
    int maxPaths = 10,
    int maxDepth = 50,
  }) {
    if (!graph.containsPerson(personAId) ||
        !graph.containsPerson(personBId)) {
      return RelationshipResult(
        personAId: personAId,
        personBId: personBId,
        type: RelationshipResultType.unrelated,
      );
    }

    if (personAId == personBId) {
      final path = RelationshipPath(
        startPersonId: personAId,
        endPersonId: personBId,
        steps: const [],
      );

      final classification = classifier.classify(
        graph: graph,
        path: path,
      );

      return RelationshipResult(
        personAId: personAId,
        personBId: personBId,
        type: _resultType(classification),
        relationshipName: classification.name,
        primaryPath: path,
      );
    }

    final paths = pathFinder.findPaths(
      graph: graph,
      startPersonId: personAId,
      endPersonId: personBId,
      maxPaths: maxPaths,
      maxDepth: maxDepth,
    );

    if (paths.isEmpty) {
      return RelationshipResult(
        personAId: personAId,
        personBId: personBId,
        type: RelationshipResultType.unrelated,
      );
    }

    final classifiedPaths = paths
        .map(
          (path) => _ClassifiedPath(
            path: path,
            classification: classifier.classify(
              graph: graph,
              path: path,
            ),
          ),
        )
        .toList();

    classifiedPaths.sort(_compareClassifiedPaths);

    final primary = classifiedPaths.first;

    final additionalPaths = classifiedPaths
        .skip(1)
        .map((item) => item.path)
        .toList(growable: false);

    return RelationshipResult(
      personAId: personAId,
      personBId: personBId,
      type: _resultType(primary.classification),
      relationshipName: primary.classification.name,
      primaryPath: primary.path,
      additionalPaths: additionalPaths,
    );
  }

  RelationshipResultType _resultType(
    RelationshipClassification classification,
  ) {
    if (classification.isUnrelated) {
      return RelationshipResultType.unrelated;
    }

    if (classification.isComplex) {
      return RelationshipResultType.complex;
    }

    if (classification.category ==
            RelationshipCategory.self) {
      return RelationshipResultType.direct;
    }

    if (classification.category ==
            RelationshipCategory.parent ||
        classification.category ==
            RelationshipCategory.child ||
        classification.category ==
            RelationshipCategory.spouseOrPartner ||
        classification.category ==
            RelationshipCategory.adoptive ||
        classification.category ==
            RelationshipCategory.step) {
      return RelationshipResultType.direct;
    }

    return RelationshipResultType.conventional;
  }

  int _compareClassifiedPaths(
    _ClassifiedPath a,
    _ClassifiedPath b,
  ) {
    final categoryComparison =
        _categoryPriority(a.classification.category)
            .compareTo(
      _categoryPriority(b.classification.category),
    );

    if (categoryComparison != 0) {
      return categoryComparison;
    }

    final lengthComparison =
        a.path.length.compareTo(b.path.length);

    if (lengthComparison != 0) {
      return lengthComparison;
    }

    return a.classification.name.compareTo(
      b.classification.name,
    );
  }

  int _categoryPriority(
    RelationshipCategory category,
  ) {
    switch (category) {
      case RelationshipCategory.self:
        return 0;

      case RelationshipCategory.parent:
      case RelationshipCategory.child:
        return 10;

      case RelationshipCategory.grandparent:
      case RelationshipCategory.grandchild:
        return 20;

      case RelationshipCategory.sibling:
      case RelationshipCategory.halfSibling:
        return 30;

      case RelationshipCategory.auntOrUncle:
      case RelationshipCategory.nieceOrNephew:
        return 40;

      case RelationshipCategory.cousin:
        return 50;

      case RelationshipCategory.spouseOrPartner:
        return 60;

      case RelationshipCategory.adoptive:
        return 70;

      case RelationshipCategory.step:
        return 80;

      case RelationshipCategory.complex:
        return 90;

      case RelationshipCategory.unrelated:
        return 100;
    }
  }
}

class _ClassifiedPath {
  final RelationshipPath path;
  final RelationshipClassification classification;

  const _ClassifiedPath({
    required this.path,
    required this.classification,
  });
}