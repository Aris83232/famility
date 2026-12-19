import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:famility/domain/entities/family_graph.dart';
import 'package:famility/domain/tree_layout/edge_router.dart';
import 'package:famility/domain/tree_layout/node_positioning_result.dart';
import 'package:famility/domain/tree_layout/orthogonal_path_finder.dart';
import 'package:famility/domain/tree_layout/tree_edge.dart';
import 'package:famility/domain/tree_layout/tree_node.dart';
import 'package:famility/domain/tree_layout/tree_point.dart';

import 'generation_resolver_test.dart' as fixtures;

// Each group forces a detour. The first and last rows have a card
// 12 units to the right of the anchor. A wider middle card blocks
// every vertical lane in that gap. These positions are deliberate,
// so this benchmark isolates routing from generation assignment.
(FamilyGraph, NodePositioningResult) _blockedGroups(int groups) {
  final nodes = <TreeNode>[];
  for (var i = 0; i < groups; i++) {
    final x = 260.0 * i;

    void add(
      String suffix,
      double left,
      double top,
      int row, {
      double width = 60,
    }) {
      nodes.add(
        TreeNode(
          person: fixtures.person('g${i}_$suffix'),
          generation: row,
          position: TreePoint(x + left, top),
          width: width,
          height: 60,
        ),
      );
    }

    add('a', 30, 30, 0);
    add('b', 102, 30, 0);
    add('c', 70, 150, 1, width: 120);
    add('d', 30, 270, 2);
    add('e', 102, 270, 2);
  }

  final graph = fixtures.graph(
    people: [for (final node in nodes) node.person],
    parents: [
      for (var i = 0; i < groups; i += 2) fixtures.parent('g${i}_a', 'g${i}_d'),
    ],
    partners: [
      for (var i = 1; i < groups; i += 2)
        fixtures.partner('g${i}_a', 'g${i}_d'),
    ],
  );

  return (
    graph,
    NodePositioningResult(nodes: nodes, width: 260.0 * groups, height: 360),
  );
}

void _checkRoutes(List<TreeEdge> edges, NodePositioningResult layout) {
  expect(edges, hasLength(layout.nodeCount ~/ 5));
  for (final edge in edges) {
    final points = edge.points;
    expect(points.length, greaterThan(4), reason: edge.id);
    expect(points.first, layout.nodeById(edge.sourcePersonId)!.rightCenter);
    expect(points.last, layout.nodeById(edge.targetPersonId)!.rightCenter);

    for (final p in points) {
      if (!p.x.isFinite ||
          !p.y.isFinite ||
          p.x < 0 ||
          p.y < 0 ||
          p.x > layout.width ||
          p.y > layout.height) {
        fail('Out of bounds: ${edge.id} at $p');
      }
    }

    // Use an independent scan of all cards, outside the timed section.
    for (var j = 1; j < points.length; j++) {
      final a = points[j - 1];
      final b = points[j];
      if (a.x != b.x && a.y != b.y) fail('Diagonal: ${edge.id}');
      final left = math.min(a.x, b.x);
      final right = math.max(a.x, b.x);
      final top = math.min(a.y, b.y);
      final bottom = math.max(a.y, b.y);

      for (final card in layout.nodes) {
        if (left < card.right &&
            right > card.left &&
            top < card.bottom &&
            bottom > card.top) {
          fail('${edge.id} crossed the interior of ${card.id}');
        }
      }
    }
  }
}

void main() {
  const router = EdgeRouter();

  test('blocked routes match full scans and survive reversed node order', () {
    final (graph, layout) = _blockedGroups(4);
    const reference = EdgeRouter(
      pathFinder: OrthogonalPathFinder(useSpatialIndex: false),
    );
    final expected = reference.route(graph, layout);
    _checkRoutes(expected, layout);
    final reversed = NodePositioningResult(
      nodes: layout.nodes.reversed.toList(),
      width: layout.width,
      height: layout.height,
    );

    for (final input in [layout, reversed]) {
      final actual = router.route(graph, input);
      expect(actual.length, expected.length);
      for (var i = 0; i < actual.length; i++) {
        expect(actual[i].id, expected[i].id);
        expect(actual[i].points, expected[i].points);
      }
    }
  });

  for (final count in [100, 500, 1000]) {
    test('forced detours with $count cards', () {
      final (graph, layout) = _blockedGroups(count ~/ 5);
      final stats = RoutingStatistics();
      final watch = Stopwatch()..start();
      final edges = router.route(graph, layout, statistics: stats);
      watch.stop();

      _checkRoutes(edges, layout);
      expect(stats.gridSearches, greaterThanOrEqualTo(edges.length));
      expect(stats.gridCoordinateBuilds, 1);
      expect(stats.expandedStates, greaterThan(0));

      debugPrint(
        'Detours: $count cards, ${edges.length} edges, '
        '${watch.elapsedMilliseconds} ms routing, '
        '${stats.gridSearches} searches, '
        '${stats.expandedStates} expanded states, '
        '${stats.obstacleChecks} obstacle checks, '
        '${stats.segmentChecks} segment checks',
      );
    }, timeout: const Timeout(Duration(minutes: 2)));
  }
}
