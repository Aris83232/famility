import 'tree_edge.dart';
import 'tree_node.dart';

class TreeLayout {
  final String familyId;

  final List<TreeNode> nodes;
  final List<TreeEdge> edges;

  final double width;
  final double height;

  final Set<String> unresolvedPersonIds;

  late final Map<String, TreeNode> _nodesById = Map.unmodifiable({
    for (final node in nodes) node.id: node,
  });

  late final Map<int, List<TreeNode>> _generationIndex =
      _buildGenerationIndex();

  late final Map<String, List<TreeEdge>> _edgeIndex = _buildEdgeIndex();

  TreeLayout({
    required this.familyId,
    required List<TreeNode> nodes,
    required List<TreeEdge> edges,
    required this.width,
    required this.height,
    Set<String> unresolvedPersonIds = const {},
  }) : nodes = List.unmodifiable(nodes),
       edges = List.unmodifiable(edges),
       unresolvedPersonIds = Set.unmodifiable(unresolvedPersonIds);

  factory TreeLayout.empty(String familyId) {
    return TreeLayout(
      familyId: familyId,
      nodes: const [],
      edges: const [],
      width: 0,
      height: 0,
    );
  }

  bool get isEmpty => nodes.isEmpty;

  bool get isNotEmpty => nodes.isNotEmpty;

  int get nodeCount => nodes.length;

  int get edgeCount => edges.length;

  bool get hasUnresolvedPeople => unresolvedPersonIds.isNotEmpty;

  int get generationCount => _generationIndex.length;

  List<int> get generations {
    final result = _generationIndex.keys.toList()..sort();

    return List.unmodifiable(result);
  }

  int? get minGeneration {
    if (isEmpty) return null;
    return generations.first;
  }

  int? get maxGeneration {
    if (isEmpty) return null;
    return generations.last;
  }

  TreeNode? nodeById(String personId) {
    return _nodesById[personId];
  }

  bool containsPerson(String personId) {
    return _nodesById.containsKey(personId);
  }

  bool isUnresolved(String personId) {
    return unresolvedPersonIds.contains(personId);
  }

  List<TreeNode> nodesInGeneration(int generation) {
    return _generationIndex[generation] ?? const [];
  }

  List<TreeEdge> edgesForPerson(String personId) {
    return _edgeIndex[personId] ?? const [];
  }

  List<TreeEdge> get parentChildEdges {
    return List.unmodifiable(edges.where((edge) => edge.isParentChild));
  }

  List<TreeEdge> get partnerEdges {
    return List.unmodifiable(edges.where((edge) => edge.isPartner));
  }

  Map<int, List<TreeNode>> _buildGenerationIndex() {
    final index = <int, List<TreeNode>>{};

    for (final node in nodes) {
      index.putIfAbsent(node.generation, () => []).add(node);
    }

    return Map.unmodifiable({
      for (final entry in index.entries)
        entry.key: List<TreeNode>.unmodifiable(entry.value),
    });
  }

  Map<String, List<TreeEdge>> _buildEdgeIndex() {
    final index = <String, List<TreeEdge>>{};

    for (final edge in edges) {
      index.putIfAbsent(edge.sourcePersonId, () => []).add(edge);

      if (edge.sourcePersonId != edge.targetPersonId) {
        index.putIfAbsent(edge.targetPersonId, () => []).add(edge);
      }
    }

    return Map.unmodifiable({
      for (final entry in index.entries)
        entry.key: List<TreeEdge>.unmodifiable(entry.value),
    });
  }
}
