import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:famility/domain/entities/family_graph.dart';
import 'package:famility/domain/tree_layout/edge_router.dart';
import 'package:famility/domain/tree_layout/node_positioner.dart';
import 'package:famility/domain/tree_layout/node_positioning_result.dart';
import 'package:famility/domain/tree_layout/orthogonal_path_finder.dart';
import 'package:famility/domain/tree_layout/tree_edge.dart';
import 'package:famility/domain/tree_layout/tree_node.dart';
import 'package:famility/domain/tree_layout/tree_point.dart';

import 'generation_resolver_test.dart' as fixtures;

const _indexedRouter = EdgeRouter();
const _referenceRouter = EdgeRouter(
  pathFinder: OrthogonalPathFinder(useSpatialIndex: false),
);

String _id(int index) => 'p${index.toString().padLeft(4, '0')}';

FamilyGraph _branchingFamily(int count) {
  return fixtures.graph(
    people: [for (var i = 0; i < count; i++) fixtures.person(_id(i))],
    parents: [
      for (var i = 1; i < count; i++)
        fixtures.parent(_id((i - 1) ~/ 2), _id(i)),
    ],
  );
}

FamilyGraph _couples(int count) {
  return fixtures.graph(
    people: [for (var i = 0; i < count * 3; i++) fixtures.person(_id(i))],
    parents: [
      for (var i = 0; i < count; i++) ...[
        fixtures.parent(_id(i * 3), _id(i * 3 + 2)),
        fixtures.parent(_id(i * 3 + 1), _id(i * 3 + 2)),
      ],
    ],
    partners: [
      for (var i = 0; i < count; i++)
        fixtures.partner(_id(i * 3), _id(i * 3 + 1)),
    ],
  );
}

TreeNode _node(
  String id,
  double x,
  double y,
  int generation, {
  double width = 60,
  double height = 60,
}) {
  return TreeNode(
    person: fixtures.person(id),
    generation: generation,
    position: TreePoint(x, y),
    width: width,
    height: height,
  );
}

void _expectSameRoutes(List<TreeEdge> first, List<TreeEdge> second) {
  expect(first.length, second.length);

  for (var i = 0; i < first.length; i++) {
    expect(first[i].id, second[i].id);
    expect(first[i].points, second[i].points, reason: first[i].id);
  }
}

void _expectSafeRoutes(
  List<TreeEdge> edges,
  NodePositioningResult positioning,
) {
  // Avoid millions of matcher allocations: only report the first failure.
  for (final edge in edges) {
    if (!edge.isRouted) fail('Unrouted edge: ${edge.id}');

    for (final point in edge.points) {
      if (!point.x.isFinite ||
          !point.y.isFinite ||
          point.x < 0 ||
          point.y < 0 ||
          point.x > positioning.width ||
          point.y > positioning.height) {
        fail('Out-of-bounds point $point on ${edge.id}');
      }
    }

    for (var i = 1; i < edge.points.length; i++) {
      final a = edge.points[i - 1];
      final b = edge.points[i];

      if (a.x != b.x && a.y != b.y) fail('Diagonal edge: ${edge.id}');

      final left = math.min(a.x, b.x);
      final right = math.max(a.x, b.x);
      final top = math.min(a.y, b.y);
      final bottom = math.max(a.y, b.y);

      for (final node in positioning.nodes) {
        final entersInterior = a.x == b.x
            ? left > node.left &&
                  left < node.right &&
                  bottom > node.top &&
                  top < node.bottom
            : top > node.top &&
                  top < node.bottom &&
                  right > node.left &&
                  left < node.right;

        if (entersInterior) {
          fail('Edge ${edge.id} enters card ${node.id}');
        }
      }
    }
  }
}

void main() {
  const positioner = NodePositioner();

  group('Routing performance and equivalence', () {
    test('indexed and unindexed routing preserve identical paths', () {
      final graph = fixtures.graph(
        people: [
          for (final id in ['a', 'b', 'c', 'd', 'e', 'f', 'g', 'h'])
            fixtures.person(id),
        ],
        parents: [
          fixtures.parent('a', 'd'),
          fixtures.parent('b', 'd'),
          fixtures.parent('a', 'e'),
          fixtures.parent('c', 'e'),
          fixtures.parent('d', 'f'),
          fixtures.parent('e', 'g'),
          fixtures.parent('a', 'h'),
          fixtures.parent('f', 'h'),
        ],
        partners: [
          fixtures.partner('a', 'b'),
          fixtures.partner('a', 'c'),
          fixtures.partner('d', 'e'),
          fixtures.partner('a', 'g'),
        ],
      );

      final positioning = positioner.position(graph);
      final indexed = _indexedRouter.route(graph, positioning);
      final reference = _referenceRouter.route(graph, positioning);

      expect(indexed, hasLength(12));
      _expectSameRoutes(indexed, reference);
      _expectSafeRoutes(indexed, positioning);
    });

    test('indexed fallback matches full-scan fallback', () {
      final source = _node('a', 20, 40, 0);
      final obstacle = _node('blocker', 120, 10, 0, height: 120);
      final target = _node('b', 230, 40, 0);
      final positioning = NodePositioningResult(
        nodes: [source, obstacle, target],
        width: 350,
        height: 200,
      );

      const indexedFinder = OrthogonalPathFinder();
      const referenceFinder = OrthogonalPathFinder(useSpatialIndex: false);

      final preferred = [source.rightCenter, target.leftCenter];
      const previous = [
        [TreePoint(100, 0), TreePoint(100, 200)],
        [TreePoint(80, 160), TreePoint(240, 160)],
      ];

      final indexed = indexedFinder.find(
        positioning: positioning,
        source: source,
        target: target,
        preferredPath: preferred,
        previousRoutes: previous,
      );

      final reference = referenceFinder.find(
        positioning: positioning,
        source: source,
        target: target,
        preferredPath: preferred,
        previousRoutes: previous,
      );

      expect(indexed.length, greaterThan(2));
      expect(indexed, reference);
      expect(indexed.first, source.rightCenter);
      expect(indexed.last, target.leftCenter);
    });

    test('reuses grid coordinates across fallback searches in one layout', () {
      final a = _node('a', 20, 40, 0);
      final obstacle = _node('blocker', 120, 10, 0, height: 120);
      final b = _node('b', 230, 40, 0);
      final positioning = NodePositioningResult(
        nodes: [a, obstacle, b],
        width: 350,
        height: 200,
      );

      const finder = OrthogonalPathFinder();
      final statistics = RoutingStatistics();

      final session = finder.createSession(positioning, statistics: statistics);

      for (var i = 0; i < 2; i++) {
        final points = finder.findInSession(
          session: session,
          source: a,
          target: b,
          preferredPath: [a.rightCenter, b.leftCenter],
        );

        expect(points.length, greaterThan(2));
        session.addRoute(points);
      }

      expect(statistics.gridSearches, greaterThanOrEqualTo(2));
      expect(statistics.gridCoordinateBuilds, 1);
      expect(statistics.expandedStates, greaterThan(0));
    });

    test('skips candidates whose lower-bound cost cannot win', () {
      final a = _node('a', 20, 40, 0);
      final b = _node('b', 230, 40, 0);

      final positioning = NodePositioningResult(
        nodes: [a, b],
        width: 350,
        height: 200,
      );

      const finder = OrthogonalPathFinder();
      final statistics = RoutingStatistics();

      final points = finder.findInSession(
        session: finder.createSession(positioning, statistics: statistics),
        source: a,
        target: b,
        preferredPath: [a.rightCenter, b.leftCenter],
        alternatives: [
          [
            a.rightCenter,
            TreePoint(a.right, 10),
            TreePoint(b.left, 10),
            b.leftCenter,
          ],
        ],
      );

      expect(points, [a.rightCenter, b.leftCenter]);
      expect(statistics.evaluatedCandidates, 1);
      expect(statistics.skippedCandidates, 1);
      expect(statistics.gridSearches, 0);
    });

    test('independent layouts do not retain previous route state', () {
      final graph = _couples(5);
      final positioning = positioner.position(graph);

      final first = _indexedRouter.route(graph, positioning);

      final otherGraph = _branchingFamily(20);
      _indexedRouter.route(otherGraph, positioner.position(otherGraph));

      final second = _indexedRouter.route(graph, positioning);

      _expectSameRoutes(first, second);
    });

    test('spatial filtering reduces exact collision and crossing checks', () {
      final graph = _couples(60);
      final positioning = positioner.position(graph);
      final indexedStats = RoutingStatistics();
      final referenceStats = RoutingStatistics();

      final indexedWatch = Stopwatch()..start();

      final indexed = _indexedRouter.route(
        graph,
        positioning,
        statistics: indexedStats,
      );

      indexedWatch.stop();

      final referenceWatch = Stopwatch()..start();

      final reference = _referenceRouter.route(
        graph,
        positioning,
        statistics: referenceStats,
      );

      referenceWatch.stop();

      _expectSameRoutes(indexed, reference);
      _expectSafeRoutes(indexed, positioning);

      expect(indexed, hasLength(180));
      expect(
        indexedStats.obstacleChecks,
        lessThan(referenceStats.obstacleChecks),
      );
      expect(
        indexedStats.segmentChecks,
        lessThan(referenceStats.segmentChecks),
      );

      debugPrint(
        '180 people / 180 edges: '
        'indexed ${indexedWatch.elapsedMilliseconds} ms, '
        'full scan ${referenceWatch.elapsedMilliseconds} ms; '
        'obstacle checks ${indexedStats.obstacleChecks}/'
        '${referenceStats.obstacleChecks}, '
        'segment checks ${indexedStats.segmentChecks}/'
        '${referenceStats.segmentChecks}',
      );
    });

    for (final count in [100, 500, 1000]) {
      test('benchmarks a connected family of $count people', () {
        final graph = _branchingFamily(count);

        final positioningWatch = Stopwatch()..start();
        final positioning = positioner.position(graph);
        positioningWatch.stop();

        final statistics = RoutingStatistics();
        final routingWatch = Stopwatch()..start();

        final edges = _indexedRouter.route(
          graph,
          positioning,
          statistics: statistics,
        );

        routingWatch.stop();

        expect(positioning.nodeCount, count);
        expect(edges, hasLength(count - 1));
        expect(edges.map((edge) => edge.id).toSet(), hasLength(count - 1));

        _expectSafeRoutes(edges, positioning);

        // Report timing, never impose a machine-dependent timing threshold.
        debugPrint(
          '$count people / ${edges.length} edges: '
          'positioning ${positioningWatch.elapsedMilliseconds} ms, '
          'routing ${routingWatch.elapsedMilliseconds} ms, '
          '${statistics.obstacleChecks} obstacle checks, '
          '${statistics.segmentChecks} segment checks, '
          '${statistics.skippedCandidates} candidates skipped, '
          '${statistics.gridSearches} grid searches',
        );
      }, timeout: const Timeout(Duration(minutes: 2)));
    }
  });
}
