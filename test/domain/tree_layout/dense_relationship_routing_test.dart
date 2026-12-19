import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:famility/domain/entities/family_graph.dart';
import 'package:famility/domain/enums/parent_relationship_type.dart';
import 'package:famility/domain/enums/partner_relationship_type.dart';
import 'package:famility/domain/tree_layout/edge_router.dart';
import 'package:famility/domain/tree_layout/node_positioner.dart';
import 'package:famility/domain/tree_layout/node_positioning_result.dart';
import 'package:famility/domain/tree_layout/orthogonal_path_finder.dart';
import 'package:famility/domain/tree_layout/tree_edge.dart';
import 'package:famility/domain/tree_layout/tree_node.dart';
import 'package:famility/domain/tree_layout/tree_point.dart';

import 'generation_resolver_test.dart' as fixtures;

const _router = EdgeRouter();
const _oldLanes = EdgeRouter(preferDenseLanes: false);
const _fullScan = EdgeRouter(
  pathFinder: OrthogonalPathFinder(useSpatialIndex: false),
);

TreeNode _card(
  String id,
  double x,
  double y,
  int row, {
  double width = 40,
  double height = 40,
}) => TreeNode(
  person: fixtures.person(id),
  generation: row,
  position: TreePoint(x, y),
  width: width,
  height: height,
);

typedef _Scene = (FamilyGraph, NodePositioningResult);

// Links have a common horizontal span. The fixed seven levels cannot
// separate eight or more of these links.
_Scene _band(
  int count, {
  bool mirror = false,
  bool invertTargets = false,
  bool reverseInput = false,
  double gap = 120,
  bool obstacle = false,
}) {
  final width = 128.0 * count + 200;
  double x(double left) => mirror ? width - left - 40 : left;
  final nodes = <TreeNode>[];
  for (var i = 0; i < count; i++) {
    final j = invertTargets ? count - 1 - i : i;
    nodes.add(_card('p$i', x(20.0 + 64 * i), 20, 0));
    nodes.add(_card('c$i', x(140.0 + 64 * (count + j)), 60 + gap, 1));
  }
  if (obstacle) {
    // Block the proposed lowest lane while keeping the middle lane clear.
    nodes.add(
      _card(
        'blocker',
        64.0 * count + 30,
        60 + gap - 20,
        0,
        width: 24,
        height: 18,
      ),
    );
  }
  final links = [for (var i = 0; i < count; i++) fixtures.parent('p$i', 'c$i')];
  final ordered = reverseInput ? nodes.reversed.toList() : nodes;
  final graph = fixtures.graph(
    people: [for (final node in ordered) node.person],
    parents: reverseInput ? links.reversed.toList() : links,
  );
  return (
    graph,
    NodePositioningResult(nodes: ordered, width: width, height: 140 + gap),
  );
}

void _same(List<TreeEdge> actual, List<TreeEdge> expected) {
  expect(actual.length, expected.length);
  for (var i = 0; i < actual.length; i++) {
    expect(actual[i].id, expected[i].id);
    expect(actual[i].points, expected[i].points, reason: actual[i].id);
  }
}

void _safe(List<TreeEdge> edges, NodePositioningResult layout) {
  expect(edges.map((edge) => edge.id).toSet(), hasLength(edges.length));
  for (final edge in edges) {
    expect(edge.isRouted, isTrue, reason: edge.id);
    final points = edge.points;
    for (final point in points) {
      if (!point.x.isFinite ||
          !point.y.isFinite ||
          point.x < 0 ||
          point.y < 0 ||
          point.x > layout.width ||
          point.y > layout.height) {
        fail('Out of bounds: ${edge.id} at $point');
      }
    }
    for (var i = 1; i < points.length; i++) {
      final a = points[i - 1];
      final b = points[i];
      if (a.x != b.x && a.y != b.y) fail('Diagonal on ${edge.id}');
      final left = math.min(a.x, b.x);
      final right = math.max(a.x, b.x);
      final top = math.min(a.y, b.y);
      final bottom = math.max(a.y, b.y);
      for (final card in layout.nodes) {
        if (left < card.right &&
            right > card.left &&
            top < card.bottom &&
            bottom > card.top) {
          fail('${edge.id} crosses ${card.id} between $a and $b');
        }
      }
    }
  }
}

// Count actual proper crossings and pairwise shared horizontal length.
// Endpoint contact and vertical runs at a shared parent are excluded.
({int crossings, double overlap}) _measure(List<TreeEdge> edges) {
  var crossings = 0;
  var overlap = 0.0;
  bool inside(double v, double a, double b) =>
      v > math.min(a, b) && v < math.max(a, b);

  for (var i = 0; i < edges.length; i++) {
    final first = edges[i].points;
    for (var j = 0; j < i; j++) {
      final second = edges[j].points;
      for (var s = 1; s < first.length; s++) {
        final a = first[s - 1];
        final b = first[s];
        for (var t = 1; t < second.length; t++) {
          final c = second[t - 1];
          final d = second[t];
          if (a.y == b.y && c.y == d.y && a.y == c.y) {
            overlap += math.max(
              0.0,
              math.min(math.max(a.x, b.x), math.max(c.x, d.x)) -
                  math.max(math.min(a.x, b.x), math.min(c.x, d.x)),
            );
          } else if (a.y == b.y &&
              c.x == d.x &&
              inside(c.x, a.x, b.x) &&
              inside(a.y, c.y, d.y)) {
            crossings++;
          } else if (a.x == b.x &&
              c.y == d.y &&
              inside(c.y, a.y, b.y) &&
              inside(a.x, c.x, d.x)) {
            crossings++;
          }
        }
      }
    }
  }
  return (crossings: crossings, overlap: overlap);
}

_Scene _blocked(int groups) {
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
        _card('g${i}_$suffix', x + left, top, row, width: width, height: 60),
      );
    }

    add('a', 30, 30, 0);
    add('b', 102, 30, 0);
    add('c', 10, 150, 1, width: 120);
    add('d', 30, 270, 2);
    add('e', 102, 270, 2);
  }

  // b-c and c-e go first. Their horizontal runs lie in the path of
  // the a-d detour, so the search must price existing segments.
  final graph = fixtures.graph(
    people: [for (final node in nodes) node.person],
    parents: [
      for (var i = 0; i < groups; i++) ...[
        fixtures.parent('g${i}_b', 'g${i}_c'),
        fixtures.parent('g${i}_c', 'g${i}_e'),
        if (i.isEven) fixtures.parent('g${i}_a', 'g${i}_d'),
      ],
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

void main() {
  group('Dense relationship routing', () {
    for (final mirror in [false, true]) {
      test('separates twelve ordered links, mirror=$mirror', () {
        final (graph, layout) = _band(12, mirror: mirror);
        final original = _oldLanes.route(graph, layout);
        final edges = _router.route(graph, layout);
        expect(edges, hasLength(12));
        _safe(edges, layout);
        final before = _measure(original);
        final after = _measure(edges);
        expect(before.overlap, greaterThan(0));
        expect(after.overlap, 0);
        expect(after.crossings, 0);
        final levels = <double>{};
        for (final edge in edges) {
          final source = layout.nodeById(edge.sourcePersonId)!;
          final target = layout.nodeById(edge.targetPersonId)!;
          expect(edge.points.first, source.bottomCenter);
          expect(edge.points.last, target.topCenter);
          levels.add(edge.points[1].y);
        }
        expect(levels, hasLength(12));
        debugPrint(
          'Ordered links (mirror=$mirror): '
          'horizontal overlap ${before.overlap} -> ${after.overlap}, '
          'crossings ${before.crossings} -> ${after.crossings}',
        );
      });
    }

    test('keeps sparse rows unchanged', () {
      final (graph, layout) = _band(7);
      _same(_router.route(graph, layout), _oldLanes.route(graph, layout));
    });

    test('a disjoint family in the same rows retains its original path', () {
      final (_, base) = _band(12);
      final nodes = [
        ...base.nodes,
        _card('other-parent', base.width + 20, 20, 0),
        _card('other-child', base.width + 180, 180, 1),
      ];
      final layout = NodePositioningResult(
        nodes: nodes,
        width: base.width + 280,
        height: base.height,
      );
      final graph = fixtures.graph(
        people: [for (final node in nodes) node.person],
        parents: [
          for (var i = 0; i < 12; i++) fixtures.parent('p$i', 'c$i'),
          fixtures.parent('other-parent', 'other-child'),
        ],
      );
      TreeEdge isolated(EdgeRouter router) => router
          .route(graph, layout)
          .singleWhere((edge) => edge.sourcePersonId == 'other-parent');
      expect(isolated(_router).points, isolated(_oldLanes).points);
    });

    test('preserves the original lanes in a narrow gap', () {
      final (graph, layout) = _band(10, gap: 38);
      final edges = _router.route(graph, layout);
      _same(edges, _oldLanes.route(graph, layout));
      _safe(edges, layout);
    });

    test('uses a different path if a card blocks a suggested lane', () {
      final (graph, layout) = _band(10, obstacle: true);
      final edges = _router.route(graph, layout);
      expect(edges, hasLength(10));
      _safe(edges, layout);
      final first = edges.singleWhere((e) => e.sourcePersonId == 'p0');
      expect(first.points[1].y, lessThanOrEqualTo(160));
    });

    test('preserves every edge when the row exceeds lane capacity', () {
      final (graph, layout) = _band(30);
      final edges = _router.route(graph, layout);
      expect(edges, hasLength(30));
      _safe(edges, layout);
      _same(edges, _fullScan.route(graph, layout));
    });

    test('ignores input order when allocating lanes', () {
      final (g1, l1) = _band(12);
      final (g2, l2) = _band(12, reverseInput: true);
      _same(_router.route(g1, l1), _router.route(g2, l2));
    });

    test('interleaved endpoints produce measured crossings', () {
      final (graph, layout) = _band(12, invertTargets: true);
      final stats = RoutingStatistics();
      final edges = _router.route(graph, layout, statistics: stats);
      expect(edges, hasLength(12));
      _safe(edges, layout);
      _same(edges, _fullScan.route(graph, layout));
      expect(stats.segmentChecks, greaterThan(0));
      final quality = _measure(edges);
      expect(quality.crossings, greaterThan(0));
      debugPrint(
        'Inverted endpoints: ${quality.crossings} crossings, '
        '${quality.overlap} shared horizontal units, '
        '${stats.segmentChecks} segment checks',
      );
    });

    test('retains shared children, multiple partners and adoption data', () {
      final graph = fixtures.graph(
        people: [
          for (final id in ['a', 'b', 'c', 'd', 'e', 'f', 'g', 'h', 'i'])
            fixtures.person(id),
        ],
        partners: [
          fixtures.partner('a', 'b', type: PartnerRelationshipType.divorced),
          fixtures.partner('a', 'c'),
          fixtures.partner('b', 'd'),
          fixtures.partner('e', 'h'),
        ],
        parents: [
          fixtures.parent('a', 'e'),
          fixtures.parent('b', 'e'),
          fixtures.parent('a', 'f'),
          fixtures.parent('b', 'f'),
          fixtures.parent('a', 'g'),
          fixtures.parent('c', 'g'),
          fixtures.parent('b', 'h'),
          fixtures.parent('d', 'h'),
          fixtures.parent('c', 'f', type: ParentRelationshipType.adoptive),
          fixtures.parent('e', 'i'),
          fixtures.parent('h', 'i'),
        ],
      );
      final layout = const NodePositioner().position(graph);
      final edges = _router.route(graph, layout);
      expect(edges, hasLength(15));
      _safe(edges, layout);
      _same(edges, _fullScan.route(graph, layout));
      expect(
        edges.where((e) => e.targetPersonId == 'f' && e.isParentChild),
        hasLength(3),
      );
      expect(
        edges.singleWhere((e) => e.id == 'parent:c-f').parentRelationship!.type,
        ParentRelationshipType.adoptive,
      );
      expect(
        edges
            .singleWhere((e) => e.id == 'partner:a-b')
            .partnerRelationship!
            .type,
        PartnerRelationshipType.divorced,
      );
    });

    test('interacting detours agree with the full scan', () {
      final (graph, layout) = _blocked(3);
      final edges = _router.route(graph, layout);
      expect(edges, hasLength(9));
      _safe(edges, layout);
      _same(edges, _fullScan.route(graph, layout));
    });

    for (final count in [100, 500, 1000]) {
      test('blocked routes with existing links and $count cards', () {
        final groups = count ~/ 5;
        final (graph, layout) = _blocked(groups);
        final stats = RoutingStatistics();
        final watch = Stopwatch()..start();
        final edges = _router.route(graph, layout, statistics: stats);
        watch.stop();
        expect(edges, hasLength(groups * 3));
        expect(stats.gridSearches, greaterThanOrEqualTo(groups));
        expect(stats.gridCoordinateBuilds, 1);
        expect(stats.segmentChecks, greaterThan(0));
        _safe(edges, layout);
        debugPrint(
          'Interacting detours: $count cards, ${edges.length} edges, '
          '${watch.elapsedMilliseconds} ms routing, '
          '${stats.gridSearches} searches, '
          '${stats.segmentChecks} segment checks, '
          '${stats.expandedStates} expanded states',
        );
      }, timeout: const Timeout(Duration(minutes: 2)));
    }
  });
}
