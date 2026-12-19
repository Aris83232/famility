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
    RoutingStatistics? statistics,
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

    if (pending.isEmpty) return const [];

    final rows = <int, List<TreeNode>>{};

    for (final node in positioning.nodes) {
      rows.putIfAbsent(node.generation, () => <TreeNode>[]).add(node);
    }

    final rowIndex = {
      for (final entry in rows.entries) entry.key: _GenerationRow(entry.value),
    };

    // Compute priorities and adjacency once per edge instead of scanning
    // the family repeatedly from inside the sort comparator.
    final planned = <_PlannedEdge>[];

    for (final edge in pending.values) {
      final source = positioning.nodeById(edge.sourcePersonId)!;
      final target = positioning.nodeById(edge.targetPersonId)!;

      final sameRow = source.generation == target.generation;
      final adjacentPartners =
          edge.isPartner &&
          sameRow &&
          !rowIndex[source.generation]!.hasIntermediate(source, target);

      final priority = adjacentPartners
          ? 0
          : edge.isParentChild &&
                target.generation == source.generation + 1 &&
                target.top >= source.bottom
          ? 1
          : 2;

      planned.add(
        _PlannedEdge(edge, source, target, priority, adjacentPartners),
      );
    }

    planned.sort((a, b) {
      final priority = a.priority.compareTo(b.priority);
      return priority != 0 ? priority : a.edge.id.compareTo(b.edge.id);
    });

    final edges = <TreeEdge>[];
    final session = pathFinder.createSession(
      positioning,
      statistics: statistics,
    );

    for (final plan in planned) {
      final candidates = plan.edge.isParentChild
          ? _parentChildPaths(plan.source, plan.target, positioning, options)
          : _partnerPaths(
              plan.source,
              plan.target,
              positioning,
              options,
              adjacentPartners: plan.adjacentPartners,
            );

      final points = pathFinder.findInSession(
        session: session,
        source: plan.source,
        target: plan.target,
        preferredPath: candidates.first,
        alternatives: candidates.skip(1).toList(),
      );

      edges.add(plan.edge.withPoints(points));
      session.addRoute(points);
    }

    edges.sort((a, b) => a.id.compareTo(b.id));
    return List.unmodifiable(edges);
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

  List<List<TreePoint>> _partnerPaths(
    TreeNode source,
    TreeNode target,
    NodePositioningResult positioning,
    TreeLayoutOptions options, {
    required bool adjacentPartners,
  }) {
    if (source.generation != target.generation) {
      return _sidePaths(source, target, positioning, options);
    }

    if (adjacentPartners) {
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

class _PlannedEdge {
  final TreeEdge edge;
  final TreeNode source;
  final TreeNode target;
  final int priority;
  final bool adjacentPartners;

  const _PlannedEdge(
    this.edge,
    this.source,
    this.target,
    this.priority,
    this.adjacentPartners,
  );
}

/// Left-sorted row plus prefix maximum right edges. The binary search
/// also supports custom positioning with unequal or overlapping cards.
class _GenerationRow {
  final List<TreeNode> _nodes;
  final List<double> _prefixRight = [];

  _GenerationRow(List<TreeNode> nodes)
    : _nodes = List<TreeNode>.of(nodes)
        ..sort((a, b) {
          final comparison = a.left.compareTo(b.left);
          return comparison != 0 ? comparison : a.id.compareTo(b.id);
        }) {
    var maximum = double.negativeInfinity;
    for (final node in _nodes) {
      maximum = math.max(maximum, node.right);
      _prefixRight.add(maximum);
    }
  }

  bool hasIntermediate(TreeNode source, TreeNode target) {
    final left = source.center.x <= target.center.x ? source : target;
    final right = left.id == source.id ? target : source;

    // Find the first position whose prefix can extend beyond left.right.
    var low = 0;
    var high = _nodes.length;

    while (low < high) {
      final middle = (low + high) ~/ 2;
      if (_prefixRight[middle] <= left.right) {
        low = middle + 1;
      } else {
        high = middle;
      }
    }

    for (var i = low; i < _nodes.length; i++) {
      final node = _nodes[i];

      if (node.left >= right.left) break;

      if (node.id != source.id &&
          node.id != target.id &&
          node.right > left.right) {
        return true;
      }
    }

    return false;
  }
}
