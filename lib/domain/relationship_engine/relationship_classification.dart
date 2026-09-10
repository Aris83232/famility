import 'relationship_category.dart';

class RelationshipClassification {
  final RelationshipCategory category;
  final String name;
  final int? generationDifference;
  final int? cousinDegree;
  final int? removal;

  const RelationshipClassification({
    required this.category,
    required this.name,
    this.generationDifference,
    this.cousinDegree,
    this.removal,
  });

  bool get isConventional =>
      category != RelationshipCategory.complex &&
      category != RelationshipCategory.unrelated;

  bool get isComplex => category == RelationshipCategory.complex;

  bool get isUnrelated => category == RelationshipCategory.unrelated;

  @override
  String toString() {
    return 'RelationshipClassification('
        'category: $category, '
        'name: $name, '
        'generationDifference: $generationDifference, '
        'cousinDegree: $cousinDegree, '
        'removal: $removal)';
  }

  @override
  bool operator ==(Object other) {
    return other is RelationshipClassification &&
        other.category == category &&
        other.name == name &&
        other.generationDifference == generationDifference &&
        other.cousinDegree == cousinDegree &&
        other.removal == removal;
  }

  @override
  int get hashCode => Object.hash(
        category,
        name,
        generationDifference,
        cousinDegree,
        removal,
      );
}