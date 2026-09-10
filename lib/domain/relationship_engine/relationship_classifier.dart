import '../entities/family_graph.dart';
import '../enums/parent_relationship_type.dart';
import 'cousin_analysis.dart';
import 'relationship_category.dart';
import 'relationship_classification.dart';
import 'relationship_path.dart';
import 'relationship_path_step.dart';
import 'sibling_analysis.dart';

class RelationshipClassifier {
  final SiblingAnalyzer siblingAnalyzer;
  final CousinAnalyzer cousinAnalyzer;

  RelationshipClassifier({
    SiblingAnalyzer? siblingAnalyzer,
    CousinAnalyzer? cousinAnalyzer,
  })  : siblingAnalyzer =
            siblingAnalyzer ?? SiblingAnalyzer(),
        cousinAnalyzer =
            cousinAnalyzer ?? CousinAnalyzer();

  RelationshipClassification classify({
    required FamilyGraph graph,
    required RelationshipPath path,
  }) {
    if (path.isEmpty) {
      return const RelationshipClassification(
        category: RelationshipCategory.self,
        name: 'Self',
        generationDifference: 0,
      );
    }

    if (path.isDirect) {
      return _classifyDirect(path);
    }

    return _classifyMultiStep(graph, path);
  }

  RelationshipClassification _classifyDirect(
    RelationshipPath path,
  ) {
    final step = path.steps.first;

    switch (step.type) {
      case RelationshipPathStepType.parent:
        return _classifyParentStep(step);

      case RelationshipPathStepType.child:
        return _classifyChildStep(step);

      case RelationshipPathStepType.partner:
        return const RelationshipClassification(
          category: RelationshipCategory.spouseOrPartner,
          name: 'Spouse or partner',
        );
    }
  }

  RelationshipClassification _classifyParentStep(
    RelationshipPathStep step,
  ) {
    switch (step.parentRelationshipType) {
      case null:
      case ParentRelationshipType.biological:
      case ParentRelationshipType.unknown:
        return const RelationshipClassification(
          category: RelationshipCategory.parent,
          name: 'Parent',
          generationDifference: 1,
        );

      case ParentRelationshipType.adoptive:
        return const RelationshipClassification(
          category: RelationshipCategory.adoptive,
          name: 'Adoptive parent',
          generationDifference: 1,
        );

      case ParentRelationshipType.step:
        return const RelationshipClassification(
          category: RelationshipCategory.step,
          name: 'Step-parent',
          generationDifference: 1,
        );
    }
  }

  RelationshipClassification _classifyChildStep(
    RelationshipPathStep step,
  ) {
    switch (step.parentRelationshipType) {
      case null:
      case ParentRelationshipType.biological:
      case ParentRelationshipType.unknown:
        return const RelationshipClassification(
          category: RelationshipCategory.child,
          name: 'Child',
          generationDifference: -1,
        );

      case ParentRelationshipType.adoptive:
        return const RelationshipClassification(
          category: RelationshipCategory.adoptive,
          name: 'Adopted child',
          generationDifference: -1,
        );

      case ParentRelationshipType.step:
        return const RelationshipClassification(
          category: RelationshipCategory.step,
          name: 'Step-child',
          generationDifference: -1,
        );
    }
  }

  RelationshipClassification _classifyMultiStep(
    FamilyGraph graph,
    RelationshipPath path,
  ) {
    /*
     * A partner connection inside a path means this particular
     * path is not a pure biological relationship path.
     *
     * We therefore don't classify it as aunt/uncle/cousin
     * from this path.
     */
    if (path.steps.any(
      (step) => step.type == RelationshipPathStepType.partner,
    )) {
      return const RelationshipClassification(
        category: RelationshipCategory.complex,
        name: 'Complex relationship',
      );
    }

    /*
     * Siblings are checked before common-ancestor
     * classification because two siblings have a common
     * biological parent at distances 1 and 1.
     */
    final siblingAnalysis = siblingAnalyzer.analyze(
      graph: graph,
      personAId: path.startPersonId,
      personBId: path.endPersonId,
    );

    if (siblingAnalysis != null) {
      if (siblingAnalysis.isFullSibling) {
        return const RelationshipClassification(
          category: RelationshipCategory.sibling,
          name: 'Sibling',
          generationDifference: 0,
        );
      }

      return const RelationshipClassification(
        category: RelationshipCategory.halfSibling,
        name: 'Half-sibling',
        generationDifference: 0,
      );
    }

    /*
     * Direct biological ancestor/descendant relationships
     * are checked before aunt/uncle/cousin classification.
     */
    final hasParentSteps = path.steps.any(
      (step) => step.type == RelationshipPathStepType.parent,
    );

    final hasChildSteps = path.steps.any(
      (step) => step.type == RelationshipPathStepType.child,
    );

    if (hasParentSteps && !hasChildSteps) {
      return _classifyAncestorRelationship(path.length);
    }

    if (hasChildSteps && !hasParentSteps) {
      return _classifyDescendantRelationship(path.length);
    }

    /*
     * Mixed parent/child path.
     *
     * This is where aunt/uncle, niece/nephew and cousins
     * are determined.
     */
    return _classifyCommonAncestorRelationship(
      graph: graph,
      path: path,
    );
  }

  RelationshipClassification _classifyCommonAncestorRelationship({
    required FamilyGraph graph,
    required RelationshipPath path,
  }) {
    final ancestor =
        cousinAnalyzer.findNearestCommonBiologicalAncestor(
      graph: graph,
      personAId: path.startPersonId,
      personBId: path.endPersonId,
    );

    if (ancestor == null) {
      return const RelationshipClassification(
        category: RelationshipCategory.complex,
        name: 'Complex relationship',
      );
    }

    final a = ancestor.distanceFromA;
    final b = ancestor.distanceFromB;

    /*
     * Aunt / uncle:
     *
     * A -> parent -> grandparent
     * B -> parent
     *
     * Distances from common ancestor:
     * A = 2
     * B = 1
     */
    if ((a == 1 && b == 2) ||
        (a == 2 && b == 1)) {
      final aIsAuntOrUncle = a == 1;

      if (aIsAuntOrUncle) {
        return const RelationshipClassification(
          category: RelationshipCategory.auntOrUncle,
          name: 'Aunt or uncle',
          generationDifference: 1,
        );
      }

      return const RelationshipClassification(
        category: RelationshipCategory.nieceOrNephew,
        name: 'Niece or nephew',
        generationDifference: -1,
      );
    }

    /*
     * Cousins:
     *
     * First cousins:
     * 2 / 2
     *
     * Second cousins:
     * 3 / 3
     *
     * First cousin once removed:
     * 2 / 3
     *
     * First cousin twice removed:
     * 2 / 4
     *
     * etc.
     */
    if (a >= 2 && b >= 2) {
      final cousinDegree =
          (a < b ? a : b) - 1;

      final removal =
          (a - b).abs();

      return RelationshipClassification(
        category: RelationshipCategory.cousin,
        name: _cousinName(
          degree: cousinDegree,
          removal: removal,
        ),
        generationDifference: a - b,
        cousinDegree: cousinDegree,
        removal: removal,
      );
    }

    return const RelationshipClassification(
      category: RelationshipCategory.complex,
      name: 'Complex relationship',
    );
  }

  String _cousinName({
    required int degree,
    required int removal,
  }) {
    final ordinal = _ordinal(degree);

    if (removal == 0) {
      return '$ordinal cousin';
    }

    final removalText =
        removal == 1
            ? 'once removed'
            : '$removal times removed';

    return '$ordinal cousin $removalText';
  }

  String _ordinal(int value) {
    switch (value) {
      case 1:
        return '1st';
      case 2:
        return '2nd';
      case 3:
        return '3rd';
      default:
        return '${value}th';
    }
  }

  RelationshipClassification _classifyAncestorRelationship(
    int generations,
  ) {
    if (generations == 1) {
      return const RelationshipClassification(
        category: RelationshipCategory.parent,
        name: 'Parent',
        generationDifference: 1,
      );
    }

    if (generations == 2) {
      return const RelationshipClassification(
        category: RelationshipCategory.grandparent,
        name: 'Grandparent',
        generationDifference: 2,
      );
    }

    return RelationshipClassification(
      category: RelationshipCategory.grandparent,
      name: '${'Great-' * (generations - 2)}grandparent',
      generationDifference: generations,
    );
  }

  RelationshipClassification _classifyDescendantRelationship(
    int generations,
  ) {
    if (generations == 1) {
      return const RelationshipClassification(
        category: RelationshipCategory.child,
        name: 'Child',
        generationDifference: -1,
      );
    }

    if (generations == 2) {
      return const RelationshipClassification(
        category: RelationshipCategory.grandchild,
        name: 'Grandchild',
        generationDifference: -2,
      );
    }

    return RelationshipClassification(
      category: RelationshipCategory.grandchild,
      name: '${'Great-' * (generations - 2)}grandchild',
      generationDifference: -generations,
    );
  }
}