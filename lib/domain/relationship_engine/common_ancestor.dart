class CommonAncestor {
  final String personId;
  final int distanceFromA;
  final int distanceFromB;

  const CommonAncestor({
    required this.personId,
    required this.distanceFromA,
    required this.distanceFromB,
  });

  int get totalDistance => distanceFromA + distanceFromB;

  @override
  bool operator ==(Object other) {
    return other is CommonAncestor &&
        other.personId == personId &&
        other.distanceFromA == distanceFromA &&
        other.distanceFromB == distanceFromB;
  }

  @override
  int get hashCode => Object.hash(
        personId,
        distanceFromA,
        distanceFromB,
      );

  @override
  String toString() {
    return 'CommonAncestor('
        'personId: $personId, '
        'distanceFromA: $distanceFromA, '
        'distanceFromB: $distanceFromB)';
  }
}