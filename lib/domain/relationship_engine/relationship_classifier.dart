import '../entities/family_graph.dart';
import '../enums/parent_relationship_type.dart';
import 'relationship_category.dart';
import 'relationship_classification.dart';
import 'relationship_path.dart';
import 'relationship_path_step.dart';

class RelationshipClassifier {
  RelationshipClassification classify({
    required FamilyGraph graph,
    required RelationshipPath path,
  }) {
    // Same person.
    if (path.isEmpty) {
      return const RelationshipClassification(
        category: RelationshipCategory.self,
        name: 'Self',
        generationDifference: 0,
      );
    }

    // Direct relationship.
    if (path.isDirect) {
      return _classifyDirect(path);
    }

    return _classifyMultiStep(path);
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
    RelationshipPath path,
  ) {
    final steps = path.steps;

    // Partner connections currently make the relationship
    // complex unless they are a direct partner relationship.
    if (steps.any(
      (step) => step.type == RelationshipPathStepType.partner,
    )) {
      return const RelationshipClassification(
        category: RelationshipCategory.complex,
        name: 'Complex relationship',
      );
    }

    final hasParentSteps = steps.any(
      (step) => step.type == RelationshipPathStepType.parent,
    );

    final hasChildSteps = steps.any(
      (step) => step.type == RelationshipPathStepType.child,
    );

    // Mixed upward/downward paths require common-ancestor
    // analysis, which will be implemented in the next stage.
    if (hasParentSteps && hasChildSteps) {
      return const RelationshipClassification(
        category: RelationshipCategory.complex,
        name: 'Complex relationship',
      );
    }

    final generationCount = steps.length;

    if (hasParentSteps) {
      return _classifyAncestorRelationship(generationCount);
    }

    if (hasChildSteps) {
      return _classifyDescendantRelationship(generationCount);
    }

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