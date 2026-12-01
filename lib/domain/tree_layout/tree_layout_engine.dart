import '../entities/family_graph.dart';
import 'edge_router.dart';
import 'node_positioner.dart';
import 'tree_layout.dart';
import 'tree_layout_options.dart';

class TreeLayoutEngine {
  final NodePositioner nodePositioner;
  final EdgeRouter edgeRouter;

  const TreeLayoutEngine({
    this.nodePositioner = const NodePositioner(),
    this.edgeRouter = const EdgeRouter(),
  });

  TreeLayout layout(
    FamilyGraph graph, {
    TreeLayoutOptions options = const TreeLayoutOptions(),
  }) {
    final positioning = nodePositioner.position(graph, options: options);

    if (positioning.isEmpty) {
      return TreeLayout.empty(graph.familyId);
    }

    final edges = edgeRouter.route(graph, positioning, options: options);

    return TreeLayout(
      familyId: graph.familyId,
      nodes: positioning.nodes,
      edges: edges,
      width: positioning.width,
      height: positioning.height,
      unresolvedPersonIds: positioning.unresolvedPersonIds,
    );
  }
}
