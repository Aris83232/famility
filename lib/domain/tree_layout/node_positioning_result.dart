import 'tree_node.dart';

class NodePositioningResult {
  final List<TreeNode> nodes;

  final double width;
  final double height;

  final Set<String> unresolvedPersonIds;

  late final Map<String, TreeNode> _nodesById = Map.unmodifiable({
    for (final node in nodes) node.id: node,
  });

  NodePositioningResult({
    required List<TreeNode> nodes,
    required this.width,
    required this.height,
    Set<String> unresolvedPersonIds = const {},
  }) : nodes = List.unmodifiable(nodes),
       unresolvedPersonIds = Set.unmodifiable(unresolvedPersonIds);

  factory NodePositioningResult.empty() {
    return NodePositioningResult(nodes: const [], width: 0, height: 0);
  }

  bool get isEmpty => nodes.isEmpty;

  int get nodeCount => nodes.length;

  bool get hasUnresolvedPeople => unresolvedPersonIds.isNotEmpty;

  TreeNode? nodeById(String personId) {
    return _nodesById[personId];
  }

  bool containsPerson(String personId) {
    return _nodesById.containsKey(personId);
  }
}
