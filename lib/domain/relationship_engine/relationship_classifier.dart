import '../entities/family_graph.dart';
import 'relationship_category.dart';
import 'relationship_classification.dart';
import 'relationship_path.dart';
import 'relationship_path_step.dart';
import '../enums/parent_relationship_type.dart';

class RelationshipClassifier {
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
      return _classifyDirect(graph, path);
    }

    return _classifyMultiStep(graph, path);
  }

  RelationshipClassification _classifyDirect(
    FamilyGraph graph,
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
    final type = step.parentRelationshipType;

    switch (type) {
      case null:
        return const RelationshipClassification(
          category: RelationshipCategory.parent,
          name: 'Parent',
          generationDifference: 1,
        );

      case ParentRelationshipType.biological:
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

      case ParentRelationshipType.unknown:
        return const RelationshipClassification(
          category: RelationshipCategory.parent,
          name: 'Parent',
          generationDifference: 1,
        );
    }
  }

  RelationshipClassification _classifyChildStep(
    RelationshipPathStep step,
  ) {
    final type = step.parentRelationshipType;

    switch (type) {
      case null:
        return const RelationshipClassification(
          category: RelationshipCategory.child,
          name: 'Child',
          generationDifference: -1,
        );

      case ParentRelationshipType.biological:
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

      case ParentRelationshipType.unknown:
        return const RelationshipClassification(
          category: RelationshipCategory.child,
          name: 'Child',
          generationDifference: -1,
        );
    }
  }

  RelationshipClassification _classifyMultiStep(
    FamilyGraph graph,
    RelationshipPath path,
  ) {
    return const RelationshipClassification(
      category: RelationshipCategory.complex,
      name: 'Complex relationship',
    );
  }
}