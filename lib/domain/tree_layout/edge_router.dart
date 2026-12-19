import 'dart:math' as math;

import '../entities/family_graph.dart';
import 'node_positioning_result.dart';
import 'orthogonal_path_finder.dart';
import 'tree_edge.dart';
import 'tree_layout_options.dart';
import 'tree_node.dart';
import 'tree_point.dart';

class EdgeRouter {
  final OrthogonalPathFinder pathFinder;

  const EdgeRouter({this.pathFinder = const OrthogonalPathFinder()});

  List<TreeEdge> route(
    FamilyGraph graph,
    NodePositioningResult positioning, {
    TreeLayoutOptions options = const TreeLayoutOptions(),
  }) {
    if (positioning.isEmpty) return const [];

    final pending = <String, TreeEdge>{};

    void add(TreeEdge edge) {
      final source = positioning.nodeById(edge.sourcePersonId);
      final target = positioning.nodeById(edge.targetPersonId);

      if (source == null || target == null || source.id == target.id) return;

      pending.putIfAbsent(edge.id, () => edge);
    }

    for (final node in positioning.nodes) {
      for (final relationship in graph.childrenOf(node.id)) {
        add(TreeEdge.parentChild(relationship: relationship));
      }

      for (final relationship in graph.partnersOf(node.id)) {
        add(TreeEdge.partner(relationship: relationship));
      }
    }

    // Route simple partner links first to preserve direct couple lines.
    // All remaining edges are processed in a stable order.
    final ordered = pending.values.toList()
      ..sort((a, b) {
        final priority = _priority(
          a,
          positioning,
        ).compareTo(_priority(b, positioning));
        return priority != 0 ? priority : a.id.compareTo(b.id);
      });

    final edges = <TreeEdge>[];
    final previousRoutes = <List<TreePoint>>[];

    for (final edge in ordered) {
      final source = positioning.nodeById(edge.sourcePersonId)!;
      final target = positioning.nodeById(edge.targetPersonId)!;

      final candidates = edge.isParentChild
          ? _parentChildPaths(source, target, positioning, options)
          : _partnerPaths(source, target, positioning, options);

      final points = pathFinder.find(
        positioning: positioning,
        source: source,
        target: target,
        preferredPath: candidates.first,
        alternatives: candidates.skip(1).toList(),
        previousRoutes: previousRoutes,
      );

      edges.add(edge.withPoints(points));
      if (points.length >= 2) previousRoutes.add(points);
    }

    edges.sort((a, b) => a.id.compareTo(b.id));
    return List.unmodifiable(edges);
  }

  int _priority(TreeEdge edge, NodePositioningResult positioning) {
    final source = positioning.nodeById(edge.sourcePersonId)!;
    final target = positioning.nodeById(edge.targetPersonId)!;

    if (edge.isPartner &&
        source.generation == target.generation &&
        !_hasIntermediateNode(source, target, positioning)) {
      return 0;
    }

    if (edge.isParentChild &&
        target.generation == source.generation + 1 &&
        target.top >= source.bottom) {
      return 1;
    }

    return 2;
  }

  List<List<TreePoint>> _parentChildPaths(
    TreeNode source,
    TreeNode target,
    NodePositioningResult positioning,
    TreeLayoutOptions options,
  ) {
    if (target.top >= source.bottom &&
        target.generation == source.generation + 1) {
      final start = source.bottomCenter;
      final end = target.topCenter;

      return [
        for (final fraction in [0.5, 0.35, 0.65, 0.2, 0.8, 0.1, 0.9])
          _horizontalLane(start, end, start.y + (end.y - start.y) * fraction),
      ];
    }

    return _sidePaths(source, target, positioning, options);
  }

  bool _hasIntermediateNode(
    TreeNode source,
    TreeNode target,
    NodePositioningResult positioning,
  ) {
    final left = source.center.x <= target.center.x ? source : target;
    final right = left.id == source.id ? target : source;

    return positioning.nodes.any(
      (node) =>
          node.id != source.id &&
          node.id != target.id &&
          node.generation == source.generation &&
          node.left < right.left &&
          node.right > left.right,
    );
  }

  List<List<TreePoint>> _partnerPaths(
    TreeNode source,
    TreeNode target,
    NodePositioningResult positioning,
    TreeLayoutOptions options,
  ) {
    if (source.generation != target.generation) {
      return _sidePaths(source, target, positioning, options);
    }

    if (!_hasIntermediateNode(source, target, positioning)) {
      final sourceIsLeft = source.center.x <= target.center.x;
      return [
        [
          sourceIsLeft ? source.rightCenter : source.leftCenter,
          sourceIsLeft ? target.leftCenter : target.rightCenter,
        ],
      ];
    }

    final start = source.topCenter;
    final end = target.topCenter;
    final rowTop = math.min(start.y, end.y);
    final available = source.generation == 0
        ? options.padding
        : options.verticalSpacing;

    final preferredClearance = math.min(20.0, available / 2);

    final lanes = <double>{
      math.max(0.0, rowTop - preferredClearance),
      for (final fraction in [0.35, 0.65, 0.2, 0.8])
        math.max(0.0, rowTop - available * fraction),
    };

    return [for (final y in lanes) _horizontalLane(start, end, y)];
  }

  List<List<TreePoint>> _sidePaths(
    TreeNode source,
    TreeNode target,
    NodePositioningResult positioning,
    TreeLayoutOptions options,
  ) {
    final start = source.rightCenter;
    final end = target.rightCenter;

    final outerEdge = positioning.width - options.padding;
    final nearEdge = math.max(start.x, end.x);
    final clearance = math.min(20.0, options.padding / 2);

    final lanes = <double>{
      math.max(0.0, outerEdge + clearance),
      for (final offset in [6.0, 12.0, 18.0, 24.0])
        math.min(positioning.width, nearEdge + offset),
      for (final fraction in [0.25, 0.75, 1.0])
        math.min(
          positioning.width,
          math.max(0.0, outerEdge + options.padding * fraction),
        ),
    };

    return [
      for (final x in lanes)
        [start, TreePoint(x, start.y), TreePoint(x, end.y), end],
    ];
  }

  List<TreePoint> _horizontalLane(TreePoint start, TreePoint end, double y) => [
    start,
    TreePoint(start.x, y),
    TreePoint(end.x, y),
    end,
  ];
}
