import 'relationship_classification.dart';
import 'relationship_path.dart';

class RelationshipExplanation {
  final RelationshipClassification classification;
  final RelationshipPath path;
  final List<String> steps;
  final String summary;

  const RelationshipExplanation({
    required this.classification,
    required this.path,
    required this.steps,
    required this.summary,
  });

  bool get hasSteps => steps.isNotEmpty;

  @override
  bool operator ==(Object other) {
    return other is RelationshipExplanation &&
        other.classification == classification &&
        other.path == path &&
        _sameList(other.steps, steps) &&
        other.summary == summary;
  }

  @override
  int get hashCode => Object.hash(
        classification,
        path,
        Object.hashAll(steps),
        summary,
      );

  @override
  String toString() {
    return 'RelationshipExplanation('
        'classification: $classification, '
        'steps: $steps, '
        'summary: $summary)';
  }

  static bool _sameList(
    List<String> a,
    List<String> b,
  ) {
    if (a.length != b.length) return false;

    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }

    return true;
  }
}