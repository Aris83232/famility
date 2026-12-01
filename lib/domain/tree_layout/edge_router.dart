import 'dart:math' as math;

import '../entities/family_graph.dart';
import 'node_positioning_result.dart';
import 'tree_edge.dart';
import 'tree_layout_options.dart';
import 'tree_node.dart';
import 'tree_point.dart';

class EdgeRouter {
  const EdgeRouter();

  List<TreeEdge> route(
    FamilyGraph graph,
    NodePositioningResult positioning, {
    TreeLayoutOptions options = const TreeLayoutOptions(),
  }) {
    if (positioning.isEmpty) {
      return const [];
    }

    final edges = <TreeEdge>[];
    final processed = <String>{};

    final nodes = positioning.nodes.toList()
      ..sort((a, b) => a.id.compareTo(b.id));

    for (final node in nodes) {
      final parentRelationships = graph.childrenOf(node.id).toList()
        ..sort((a, b) => a.id.compareTo(b.id));

      for (final relationship in parentRelationships) {
        final edge = TreeEdge.parentChild(relationship: relationship);

        if (!processed.add(edge.id)) continue;

        final source = positioning.nodeById(edge.sourcePersonId);

        final target = positioning.nodeById(edge.targetPersonId);

        if (source == null || target == null || source.id == target.id) {
          continue;
        }

        final points = _routeParentChild(source, target, positioning, options);

        edges.add(edge.withPoints(points));
      }

      final partnerRelationships = graph.partnersOf(node.id).toList()
        ..sort((a, b) => a.id.compareTo(b.id));

      for (final relationship in partnerRelationships) {
        final edge = TreeEdge.partner(relationship: relationship);

        if (!processed.add(edge.id)) continue;

        final source = positioning.nodeById(edge.sourcePersonId);

        final target = positioning.nodeById(edge.targetPersonId);

        if (source == null || target == null || source.id == target.id) {
          continue;
        }

        final points = _routePartner(source, target, positioning, options);

        edges.add(edge.withPoints(points));
      }
    }

    edges.sort((a, b) => a.id.compareTo(b.id));

    return List<TreeEdge>.unmodifiable(edges);
  }

  List<TreePoint> _routeParentChild(
    TreeNode source,
    TreeNode target,
    NodePositioningResult positioning,
    TreeLayoutOptions options,
  ) {
    if (target.top >= source.bottom &&
        target.generation == source.generation + 1) {
      final start = source.bottomCenter;
      final end = target.topCenter;

      final middleY = (start.y + end.y) / 2;

      return _simplify([
        start,
        TreePoint(start.x, middleY),
        TreePoint(end.x, middleY),
        end,
      ]);
    }

    return _routeSide(source, target, positioning, options);
  }

  List<TreePoint> _routePartner(
    TreeNode source,
    TreeNode target,
    NodePositioningResult positioning,
    TreeLayoutOptions options,
  ) {
    if (source.generation != target.generation) {
      return _routeSide(source, target, positioning, options);
    }

    final sourceIsLeft = source.center.x <= target.center.x;

    final left = sourceIsLeft ? source : target;
    final right = sourceIsLeft ? target : source;

    final hasIntermediateNode = positioning.nodes.any((node) {
      return node.id != source.id &&
          node.id != target.id &&
          node.generation == source.generation &&
          node.left < right.left &&
          node.right > left.right;
    });

    if (!hasIntermediateNode) {
      final points = [left.rightCenter, right.leftCenter];

      return sourceIsLeft ? points : points.reversed.toList();
    }

    final clearance = math.min(
      20.0,
      source.generation == 0
          ? options.padding / 2
          : options.verticalSpacing / 2,
    );

    final start = source.topCenter;
    final end = target.topCenter;

    final routeY = math.max(0.0, math.min(start.y, end.y) - clearance);

    return _simplify([
      start,
      TreePoint(start.x, routeY),
      TreePoint(end.x, routeY),
      end,
    ]);
  }

  List<TreePoint> _routeSide(
    TreeNode source,
    TreeNode target,
    NodePositioningResult positioning,
    TreeLayoutOptions options,
  ) {
    final clearance = math.min(20.0, options.padding / 2);

    final routeX = math.max(
      0.0,
      positioning.width - options.padding + clearance,
    );

    final start = source.rightCenter;
    final end = target.rightCenter;

    return _simplify([
      start,
      TreePoint(routeX, start.y),
      TreePoint(routeX, end.y),
      end,
    ]);
  }

  List<TreePoint> _simplify(List<TreePoint> points) {
    final result = <TreePoint>[];

    for (final point in points) {
      if (result.isNotEmpty && result.last == point) {
        continue;
      }

      result.add(point);
    }

    var index = 1;

    while (index < result.length - 1) {
      final previous = result[index - 1];
      final current = result[index];
      final next = result[index + 1];

      final vertical = previous.x == current.x && current.x == next.x;

      final horizontal = previous.y == current.y && current.y == next.y;

      final between =
          current.x >= math.min(previous.x, next.x) &&
          current.x <= math.max(previous.x, next.x) &&
          current.y >= math.min(previous.y, next.y) &&
          current.y <= math.max(previous.y, next.y);

      if ((vertical || horizontal) && between) {
        result.removeAt(index);
      } else {
        index++;
      }
    }

    return result;
  }
}
