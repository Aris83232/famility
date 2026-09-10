import '../entities/family_graph.dart';
import '../enums/parent_relationship_type.dart';
import 'relationship_category.dart';
import 'relationship_classification.dart';
import 'relationship_path.dart';
import 'relationship_path_step.dart';
import 'sibling_analysis.dart';

class RelationshipClassifier {
  final SiblingAnalyzer siblingAnalyzer;

  RelationshipClassifier({
    SiblingAnalyzer? siblingAnalyzer,
  }) : siblingAnalyzer = siblingAnalyzer ?? SiblingAnalyzer();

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
    // Partner connections inside a multi-step path are not
    // currently classified as conventional blood relationships.
    if (path.steps.any(
      (step) => step.type == RelationshipPathStepType.partner,
    )) {
      return const RelationshipClassification(
        category: RelationshipCategory.complex,
        name: 'Complex relationship',
      );
    }

    // Check for sibling relationships.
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

    final hasParentSteps = path.steps.any(
      (step) => step.type == RelationshipPathStepType.parent,
    );

    final hasChildSteps = path.steps.any(
      (step) => step.type == RelationshipPathStepType.child,
    );

    // Pure ancestor path.
    if (hasParentSteps && !hasChildSteps) {
      return _classifyAncestorRelationship(path.length);
    }

    // Pure descendant path.
    if (hasChildSteps && !hasParentSteps) {
      return _classifyDescendantRelationship(path.length);
    }

    // Mixed parent/child paths will be handled by common-ancestor
    // analysis in the next stage.
    return const RelationshipClassification(
      category: RelationshipCategory.complex,
      name: 'Complex relationship',
    );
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