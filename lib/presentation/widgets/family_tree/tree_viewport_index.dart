import 'dart:ui' show Rect;

import '../../../domain/tree_layout/routing_spatial_index.dart';
import '../../../domain/tree_layout/tree_edge.dart';
import '../../../domain/tree_layout/tree_layout.dart';
import '../../../domain/tree_layout/tree_node.dart';

/// Scene-space index for one immutable layout. The router's spatial
/// hash preserves insertion order and handles exceptionally long spans.
class TreeViewportIndex {
  final TreeLayout _layout;
  final _cards = RoutingSpatialIndex<int>(cellSize: 256);
  final _segments = RoutingSpatialIndex<int>(cellSize: 256);

  TreeViewportIndex(this._layout) {
    for (var i = 0; i < _layout.nodes.length; i++) {
      final node = _layout.nodes[i];
      _cards.add(
        i,
        RoutingBounds(node.left, node.top, node.right, node.bottom),
      );
    }

    for (var i = 0; i < _layout.edges.length; i++) {
      final points = _layout.edges[i].points;
      if (points.length < 2 ||
          points.any((point) => !point.x.isFinite || !point.y.isFinite)) {
        continue;
      }

      // A long connector can cross the viewport with both cards offscreen.
      // Index each segment individually so the inside of an empty bend
      // does not count as a visible line.
      for (var j = 1; j < points.length; j++) {
        _segments.add(i, RoutingBounds.segment(points[j - 1], points[j]));
      }
    }
  }

  ({List<TreeNode> nodes, List<TreeEdge> edges}) query(Rect area) {
    if (area.isEmpty || !area.isFinite) {
      return (nodes: const <TreeNode>[], edges: const <TreeEdge>[]);
    }

    final bounds = RoutingBounds(area.left, area.top, area.right, area.bottom);
    final ids = _segments.query(bounds).toSet();
    return (
      nodes: List<TreeNode>.unmodifiable(
        _cards.query(bounds).map((i) => _layout.nodes[i]),
      ),
      edges: List<TreeEdge>.unmodifiable(ids.map((i) => _layout.edges[i])),
    );
  }
}
