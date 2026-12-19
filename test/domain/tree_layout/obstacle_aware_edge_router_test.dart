import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';

import 'package:famility/domain/tree_layout/edge_router.dart';
import 'package:famility/domain/tree_layout/node_positioning_result.dart';
import 'package:famility/domain/tree_layout/orthogonal_path_finder.dart';
import 'package:famility/domain/tree_layout/tree_edge.dart';
import 'package:famility/domain/tree_layout/tree_layout_engine.dart';
import 'package:famility/domain/tree_layout/tree_layout_options.dart';
import 'package:famility/domain/tree_layout/tree_node.dart';
import 'package:famility/domain/tree_layout/tree_point.dart';

import 'generation_resolver_test.dart' as fixtures;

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

NodePositioningResult _positioning(
  List<TreeNode> nodes, {
  double width = 500,
  double height = 400,
}) {
  return NodePositioningResult(nodes: nodes, width: width, height: height);
}

void _expectSafe(List<TreePoint> points, NodePositioningResult positioning) {
  expect(points.length, greaterThanOrEqualTo(2));

  for (final point in points) {
    expect(point.x, inInclusiveRange(0, positioning.width));
    expect(point.y, inInclusiveRange(0, positioning.height));
  }

  for (var i = 1; i < points.length; i++) {
    final a = points[i - 1];
    final b = points[i];
    expect(a.x == b.x || a.y == b.y, isTrue);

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

      expect(
        entersInterior,
        isFalse,
        reason: 'Segment $a to $b intersects card ${node.id}',
      );
    }
  }
}

double _horizontalOverlap(TreeEdge first, TreeEdge second) {
  var overlap = 0.0;

  for (var i = 1; i < first.points.length; i++) {
    final a = first.points[i - 1];
    final b = first.points[i];
    if (a.y != b.y) continue;

    for (var j = 1; j < second.points.length; j++) {
      final c = second.points[j - 1];
      final d = second.points[j];
      if (c.y != d.y || a.y != c.y) continue;

      overlap += math.max(
        0.0,
        math.min(math.max(a.x, b.x), math.max(c.x, d.x)) -
            math.max(math.min(a.x, b.x), math.min(c.x, d.x)),
      );
    }
  }

  return overlap;
}

bool _properCrossing(TreeEdge first, TreeEdge second) {
  bool between(double v, double a, double b) =>
      v > math.min(a, b) && v < math.max(a, b);

  for (var i = 1; i < first.points.length; i++) {
    final a = first.points[i - 1];
    final b = first.points[i];

    for (var j = 1; j < second.points.length; j++) {
      final c = second.points[j - 1];
      final d = second.points[j];

      if (a.y == b.y &&
          c.x == d.x &&
          between(c.x, a.x, b.x) &&
          between(a.y, c.y, d.y)) {
        return true;
      }

      if (a.x == b.x &&
          c.y == d.y &&
          between(c.y, a.y, b.y) &&
          between(a.x, c.x, d.x)) {
        return true;
      }
    }
  }
  return false;
}

void main() {
  const router = EdgeRouter();
  const finder = OrthogonalPathFinder();

  group('Obstacle-aware routing', () {
    test('keeps a clear direct route unchanged', () {
      final source = _node('a', 20, 40, 0);
      final target = _node('b', 230, 40, 0);
      final positioning = _positioning([source, target]);
      final preferred = [source.rightCenter, target.leftCenter];

      final points = finder.find(
        positioning: positioning,
        source: source,
        target: target,
        preferredPath: preferred,
      );

      expect(points, preferred);
      _expectSafe(points, positioning);
    });

    test('searches around an intervening card', () {
      final source = _node('a', 20, 40, 0);
      final obstacle = _node('blocker', 120, 10, 0, height: 120);
      final target = _node('b', 230, 40, 0);
      final positioning = _positioning([source, obstacle, target]);

      final points = finder.find(
        positioning: positioning,
        source: source,
        target: target,
        preferredPath: [source.rightCenter, target.leftCenter],
      );

      expect(points.first, source.rightCenter);
      expect(points.last, target.leftCenter);
      expect(points.length, greaterThan(2));
      _expectSafe(points, positioning);
      expect(() => points.clear(), throwsUnsupportedError);
    });

    test('rejects a path that crosses its own endpoint card', () {
      final source = _node('a', 20, 40, 0);
      final target = _node('b', 230, 40, 0);
      final positioning = _positioning([source, target]);

      final points = finder.find(
        positioning: positioning,
        source: source,
        target: target,
        preferredPath: [source.leftCenter, target.leftCenter],
      );

      expect(points.first, source.leftCenter);
      expect(points.last, target.leftCenter);
      _expectSafe(points, positioning);
    });

    test('retains safe boundary routing in a very narrow gap', () {
      final source = _node('a', 0, 20, 0);
      final obstacle = _node('blocker', 65, 0, 0, height: 100);
      final target = _node('b', 130, 20, 0);
      final positioning = _positioning(
        [source, obstacle, target],
        width: 190,
        height: 100,
      );

      final points = finder.find(
        positioning: positioning,
        source: source,
        target: target,
        preferredPath: [source.rightCenter, target.leftCenter],
      );

      expect(points.first, source.rightCenter);
      expect(points.last, target.leftCenter);
      _expectSafe(points, positioning);
    });

    test('does not invent an unsafe route from an obstructed anchor', () {
      final source = _node('a', 20, 40, 0);
      final obstacle = _node('blocker', 70, 20, 0, height: 100);
      final target = _node('b', 230, 40, 0);
      final positioning = _positioning([source, obstacle, target]);

      final points = finder.find(
        positioning: positioning,
        source: source,
        target: target,
        preferredPath: [source.rightCenter, target.leftCenter],
      );

      expect(points, isEmpty);
    });

    test('preserves a direct adjacent partner link', () {
      final a = _node('a', 30, 30, 0);
      final b = _node('b', 120, 30, 0);
      final positioning = _positioning([a, b]);
      final graph = fixtures.graph(
        people: [a.person, b.person],
        partners: [fixtures.partner('b', 'a')],
      );

      final edge = router.route(graph, positioning).single;

      expect(edge.points, [b.leftCenter, a.rightCenter]);
      _expectSafe(edge.points, positioning);
    });

    test('routes non-adjacent partners above the intermediate card', () {
      final a = _node('a', 40, 40, 0);
      final b = _node('b', 130, 40, 0);
      final c = _node('c', 220, 40, 0);
      final positioning = _positioning([a, b, c]);
      final graph = fixtures.graph(
        people: [a.person, b.person, c.person],
        partners: [fixtures.partner('a', 'c')],
      );

      final edge = router.route(graph, positioning).single;

      expect(edge.points.first, a.topCenter);
      expect(edge.points.last, c.topCenter);
      expect(edge.points.any((point) => point.y < a.top), isTrue);
      _expectSafe(edge.points, positioning);
    });

    test('detours blocked cross-generation partner links', () {
      final a = _node('a', 30, 30, 0);
      final b = _node('b', 102, 30, 0);
      final c = _node('c', 70, 150, 1, width: 120);
      final d = _node('d', 30, 270, 2);
      final e = _node('e', 102, 270, 2);
      final positioning = _positioning([a, b, c, d, e]);
      final graph = fixtures.graph(
        people: positioning.nodes.map((node) => node.person).toList(),
        partners: [fixtures.partner('a', 'd')],
      );

      final edge = router.route(graph, positioning).single;

      expect(edge.points.first, a.rightCenter);
      expect(edge.points.last, d.rightCenter);
      expect(edge.points.length, greaterThan(4));
      _expectSafe(edge.points, positioning);
    });

    test('detours parent links that skip a generation', () {
      final a = _node('a', 30, 30, 0);
      final b = _node('b', 102, 30, 0);
      final c = _node('c', 70, 150, 1, width: 120);
      final d = _node('d', 30, 270, 2);
      final e = _node('e', 102, 270, 2);
      final positioning = _positioning([a, b, c, d, e]);
      final graph = fixtures.graph(
        people: positioning.nodes.map((node) => node.person).toList(),
        parents: [fixtures.parent('a', 'd')],
      );

      final edge = router.route(graph, positioning).single;

      expect(edge.isParentChild, isTrue);
      _expectSafe(edge.points, positioning);
    });

    test('separates overlapping parent-child lanes without a crossing', () {
      final a = _node('a', 40, 40, 0);
      final b = _node('b', 160, 40, 0);
      final c = _node('c', 260, 280, 1);
      final d = _node('d', 380, 280, 1);
      final positioning = _positioning([a, b, c, d]);
      final graph = fixtures.graph(
        people: positioning.nodes.map((node) => node.person).toList(),
        parents: [fixtures.parent('a', 'c'), fixtures.parent('b', 'd')],
      );

      final edges = router.route(graph, positioning);

      expect(edges, hasLength(2));
      expect(edges[0].points.first, a.bottomCenter);
      expect(edges[0].points.last, c.topCenter);
      expect(edges[1].points.first, b.bottomCenter);
      expect(edges[1].points.last, d.topCenter);
      expect(_horizontalOverlap(edges[0], edges[1]), 0);
      expect(_properCrossing(edges[0], edges[1]), isFalse);

      for (final edge in edges) {
        _expectSafe(edge.points, positioning);
      }
    });

    test('produces identical paths when input order changes', () {
      final nodes = [
        _node('a', 40, 40, 0),
        _node('b', 160, 40, 0),
        _node('c', 260, 280, 1),
        _node('d', 380, 280, 1),
      ];

      final people = nodes.map((node) => node.person).toList();
      final parents = [fixtures.parent('a', 'c'), fixtures.parent('b', 'd')];

      final first = router.route(
        fixtures.graph(people: people, parents: parents),
        _positioning(nodes),
      );

      final second = router.route(
        fixtures.graph(
          people: people.reversed.toList(),
          parents: parents.reversed.toList(),
        ),
        _positioning(nodes.reversed.toList()),
      );

      expect(second.map((edge) => edge.id), first.map((edge) => edge.id));

      for (var i = 0; i < first.length; i++) {
        expect(second[i].points, first[i].points);
      }
    });

    test('keeps touching partners when partner spacing is zero', () {
      final graph = fixtures.graph(
        people: [fixtures.person('a'), fixtures.person('b')],
        partners: [fixtures.partner('a', 'b')],
      );

      final layout = const TreeLayoutEngine().layout(
        graph,
        options: const TreeLayoutOptions(partnerSpacing: 0, padding: 0),
      );

      expect(layout.edges, hasLength(1));
      expect(layout.edges.single.isRouted, isTrue);
      _expectSafe(
        layout.edges.single.points,
        _positioning(layout.nodes, width: layout.width, height: layout.height),
      );
    });

    test('validates all routes in an integrated complex family', () {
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

      final layout = const TreeLayoutEngine().layout(graph);
      final positioning = _positioning(
        layout.nodes,
        width: layout.width,
        height: layout.height,
      );

      expect(layout.nodeCount, 8);
      expect(layout.edgeCount, 12);

      for (final edge in layout.edges) {
        _expectSafe(edge.points, positioning);
      }
    });
  });
}
