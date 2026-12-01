import 'package:flutter_test/flutter_test.dart';

import 'package:famility/domain/enums/parent_relationship_type.dart';
import 'package:famility/domain/enums/partner_relationship_type.dart';
import 'package:famility/domain/tree_layout/edge_router.dart';
import 'package:famility/domain/tree_layout/node_positioner.dart';
import 'package:famility/domain/tree_layout/tree_edge.dart';

import 'generation_resolver_test.dart' as fixtures;

bool isOrthogonal(TreeEdge edge) {
  for (var i = 1; i < edge.points.length; i++) {
    final previous = edge.points[i - 1];
    final current = edge.points[i];

    if (previous.x != current.x && previous.y != current.y) {
      return false;
    }
  }

  return true;
}

void main() {
  const router = EdgeRouter();
  const positioner = NodePositioner();

  group('EdgeRouter', () {
    test('returns no edges for an empty graph', () {
      final graph = fixtures.graph();

      final edges = router.route(graph, positioner.position(graph));

      expect(edges, isEmpty);
    });

    test('returns no edges for isolated people', () {
      final graph = fixtures.graph(
        people: [fixtures.person('p1'), fixtures.person('p2')],
      );

      final edges = router.route(graph, positioner.position(graph));

      expect(edges, isEmpty);
    });

    test('routes a parent-child connection', () {
      final graph = fixtures.graph(
        people: [fixtures.person('p1'), fixtures.person('p2')],
        parents: [fixtures.parent('p1', 'p2')],
      );

      final positioning = positioner.position(graph);
      final edges = router.route(graph, positioning);

      expect(edges, hasLength(1));

      final edge = edges.single;

      expect(edge.isParentChild, isTrue);
      expect(edge.isRouted, isTrue);
      expect(edge.sourcePersonId, 'p1');
      expect(edge.targetPersonId, 'p2');

      expect(edge.points.first, positioning.nodeById('p1')!.bottomCenter);

      expect(edge.points.last, positioning.nodeById('p2')!.topCenter);

      expect(isOrthogonal(edge), isTrue);
    });

    test('routes adjacent partners horizontally', () {
      final graph = fixtures.graph(
        people: [fixtures.person('p1'), fixtures.person('p2')],
        partners: [fixtures.partner('p1', 'p2')],
      );

      final positioning = positioner.position(graph);
      final edges = router.route(graph, positioning);

      expect(edges, hasLength(1));

      final edge = edges.single;

      expect(edge.isPartner, isTrue);
      expect(edge.points, hasLength(2));

      expect(edge.points.first, positioning.nodeById('p1')!.rightCenter);

      expect(edge.points.last, positioning.nodeById('p2')!.leftCenter);

      expect(edge.points.first.y, edge.points.last.y);
    });

    test('preserves reversed partner direction', () {
      final graph = fixtures.graph(
        people: [fixtures.person('p1'), fixtures.person('p2')],
        partners: [fixtures.partner('p2', 'p1')],
      );

      final positioning = positioner.position(graph);
      final edges = router.route(graph, positioning);

      final edge = edges.single;

      expect(edge.sourcePersonId, 'p2');
      expect(edge.targetPersonId, 'p1');

      expect(edge.points.first, positioning.nodeById('p2')!.leftCenter);

      expect(edge.points.last, positioning.nodeById('p1')!.rightCenter);
    });

    test('does not duplicate partner edges', () {
      final graph = fixtures.graph(
        people: [fixtures.person('p1'), fixtures.person('p2')],
        partners: [fixtures.partner('p1', 'p2')],
      );

      final edges = router.route(graph, positioner.position(graph));

      expect(edges, hasLength(1));
    });

    test('routes non-adjacent partners above their row', () {
      final graph = fixtures.graph(
        people: [
          fixtures.person('p1'),
          fixtures.person('p2'),
          fixtures.person('p3'),
          fixtures.person('p4'),
        ],
        partners: [
          fixtures.partner('p1', 'p2'),
          fixtures.partner('p1', 'p3'),
          fixtures.partner('p1', 'p4'),
        ],
      );

      final positioning = positioner.position(graph);
      final edges = router.route(graph, positioning);

      final source = positioning.nodeById('p1')!;

      final nonAdjacentEdges = edges
          .where((edge) => edge.points.any((point) => point.y < source.top))
          .toList();

      expect(edges, hasLength(3));
      expect(nonAdjacentEdges, hasLength(1));
      expect(nonAdjacentEdges.single.points.length, greaterThan(2));
      expect(isOrthogonal(nonAdjacentEdges.single), isTrue);
    });

    test('routes cross-generation partners', () {
      final graph = fixtures.graph(
        people: [
          fixtures.person('p1'),
          fixtures.person('p2'),
          fixtures.person('p3'),
        ],
        parents: [fixtures.parent('p1', 'p2'), fixtures.parent('p2', 'p3')],
        partners: [fixtures.partner('p1', 'p3')],
      );

      final positioning = positioner.position(graph);
      final edges = router.route(graph, positioning);

      final edge = edges.firstWhere((edge) => edge.isPartner);

      expect(edge.isRouted, isTrue);
      expect(isOrthogonal(edge), isTrue);

      expect(edge.points.first, positioning.nodeById('p1')!.rightCenter);

      expect(edge.points.last, positioning.nodeById('p3')!.rightCenter);
    });

    test('preserves adoptive relationship metadata', () {
      final graph = fixtures.graph(
        people: [fixtures.person('p1'), fixtures.person('p2')],
        parents: [
          fixtures.parent('p1', 'p2', type: ParentRelationshipType.adoptive),
        ],
      );

      final edges = router.route(graph, positioner.position(graph));

      expect(
        edges.single.parentRelationship!.type,
        ParentRelationshipType.adoptive,
      );
    });

    test('preserves former partner metadata', () {
      final graph = fixtures.graph(
        people: [fixtures.person('p1'), fixtures.person('p2')],
        partners: [
          fixtures.partner('p1', 'p2', type: PartnerRelationshipType.divorced),
        ],
      );

      final edges = router.route(graph, positioner.position(graph));

      expect(
        edges.single.partnerRelationship!.type,
        PartnerRelationshipType.divorced,
      );
    });

    test('ignores deleted relationships', () {
      final graph = fixtures.graph(
        people: [fixtures.person('p1'), fixtures.person('p2')],
        parents: [fixtures.parent('p1', 'p2', deletedAt: fixtures.now)],
      );

      final edges = router.route(graph, positioner.position(graph));

      expect(edges, isEmpty);
    });

    test('ignores missing relationship endpoints', () {
      final graph = fixtures.graph(
        people: [fixtures.person('p1')],
        parents: [fixtures.parent('p1', 'missing')],
        partners: [fixtures.partner('p1', 'missing')],
      );

      final edges = router.route(graph, positioner.position(graph));

      expect(edges, isEmpty);
    });

    test('ignores self-referencing relationships', () {
      final graph = fixtures.graph(
        people: [fixtures.person('p1')],
        parents: [fixtures.parent('p1', 'p1')],
        partners: [fixtures.partner('p1', 'p1')],
      );

      final edges = router.route(graph, positioner.position(graph));

      expect(edges, isEmpty);
    });

    test('keeps connector points within canvas bounds', () {
      final graph = fixtures.graph(
        people: [
          fixtures.person('p1'),
          fixtures.person('p2'),
          fixtures.person('p3'),
          fixtures.person('p4'),
        ],
        parents: [fixtures.parent('p1', 'p2'), fixtures.parent('p2', 'p3')],
        partners: [fixtures.partner('p1', 'p3'), fixtures.partner('p1', 'p4')],
      );

      final positioning = positioner.position(graph);
      final edges = router.route(graph, positioning);

      for (final edge in edges) {
        for (final point in edge.points) {
          expect(point.x, greaterThanOrEqualTo(0));
          expect(point.y, greaterThanOrEqualTo(0));

          expect(point.x, lessThanOrEqualTo(positioning.width));

          expect(point.y, lessThanOrEqualTo(positioning.height));
        }
      }
    });

    test('returns immutable edges and route points', () {
      final graph = fixtures.graph(
        people: [fixtures.person('p1'), fixtures.person('p2')],
        partners: [fixtures.partner('p1', 'p2')],
      );

      final edges = router.route(graph, positioner.position(graph));

      expect(() => edges.clear(), throwsUnsupportedError);

      expect(() => edges.single.points.clear(), throwsUnsupportedError);
    });
  });
}
