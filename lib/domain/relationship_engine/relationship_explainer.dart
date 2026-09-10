import '../entities/family_graph.dart';
import '../enums/parent_relationship_type.dart';
import 'relationship_classification.dart';
import 'relationship_explanation.dart';
import 'relationship_path.dart';
import 'relationship_path_step.dart';

class RelationshipExplainer {
  RelationshipExplanation explain({
    required FamilyGraph graph,
    required RelationshipClassification classification,
    required RelationshipPath path,
  }) {
    final steps = path.steps
        .map(
          (step) => _describeStep(
            graph: graph,
            step: step,
          ),
        )
        .toList(growable: false);

    final summary = _buildSummary(
      classification: classification,
      steps: steps,
    );

    return RelationshipExplanation(
      classification: classification,
      path: path,
      steps: steps,
      summary: summary,
    );
  }

  String _describeStep({
    required FamilyGraph graph,
    required RelationshipPathStep step,
  }) {
    final person = graph.personById(step.toPersonId);

    final personName = person?.name ?? 'Unknown person';

    switch (step.type) {
      case RelationshipPathStepType.parent:
        return '${_parentTypeName(step.parentRelationshipType)} → '
            '$personName';

      case RelationshipPathStepType.child:
        return '${_childTypeName(step.parentRelationshipType)} → '
            '$personName';

      case RelationshipPathStepType.partner:
        return 'Partner → $personName';
    }
  }

  String _parentTypeName(
    ParentRelationshipType? type,
  ) {
    switch (type) {
      case ParentRelationshipType.adoptive:
        return 'Adoptive parent';

      case ParentRelationshipType.step:
        return 'Step-parent';

      case ParentRelationshipType.biological:
        return 'Biological parent';

      case ParentRelationshipType.unknown:
      case null:
        return 'Parent';
    }
  }

  String _childTypeName(
    ParentRelationshipType? type,
  ) {
    switch (type) {
      case ParentRelationshipType.adoptive:
        return 'Adopted child';

      case ParentRelationshipType.step:
        return 'Step-child';

      case ParentRelationshipType.biological:
        return 'Biological child';

      case ParentRelationshipType.unknown:
      case null:
        return 'Child';
    }
  }

  String _buildSummary({
    required RelationshipClassification classification,
    required List<String> steps,
  }) {
    if (steps.isEmpty) {
      return classification.name;
    }

    return '${classification.name}: ${steps.join(' → ')}';
  }
}