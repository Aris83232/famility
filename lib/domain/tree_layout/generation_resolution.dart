class GenerationResolution {
  final Map<String, int> generations;

  final Set<String> unresolvedPersonIds;

  GenerationResolution({
    required Map<String, int> generations,
    Set<String> unresolvedPersonIds = const {},
  }) : generations = Map.unmodifiable(generations),
       unresolvedPersonIds = Set.unmodifiable(unresolvedPersonIds);

  factory GenerationResolution.empty() {
    return GenerationResolution(generations: const {});
  }

  bool get isEmpty => generations.isEmpty;

  bool get hasUnresolvedPeople => unresolvedPersonIds.isNotEmpty;

  int get personCount => generations.length;

  int? generationOf(String personId) {
    return generations[personId];
  }

  int get minGeneration {
    if (generations.isEmpty) return 0;

    return generations.values.reduce((a, b) => a < b ? a : b);
  }

  int get maxGeneration {
    if (generations.isEmpty) return 0;

    return generations.values.reduce((a, b) => a > b ? a : b);
  }

  int get generationCount {
    if (generations.isEmpty) return 0;

    return generations.values.toSet().length;
  }

  List<String> peopleInGeneration(int generation) {
    final people = generations.entries
        .where((entry) => entry.value == generation)
        .map((entry) => entry.key)
        .toList();

    people.sort();

    return List.unmodifiable(people);
  }
}
