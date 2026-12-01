import 'package:flutter_test/flutter_test.dart';

import 'package:famility/domain/entities/family_graph.dart';
import 'package:famility/domain/enums/parent_relationship_type.dart';
import 'package:famility/domain/tree_layout/family_grouping_resolver.dart';
import 'package:famility/domain/tree_layout/family_row_orderer.dart';
import 'package:famility/domain/tree_layout/node_positioner.dart';
import 'package:famility/domain/tree_layout/tree_layout_engine.dart';

import 'generation_resolver_test.dart' as fixtures;

FamilyGraph blendedGraph() {
  return fixtures.graph(
    people: [
      for (final id in ['a', 'b', 'c', 'x1', 'x2', 'y1', 'y2'])
        fixtures.person(id),
    ],
    partners: [fixtures.partner('a', 'b'), fixtures.partner('a', 'c')],
    parents: [
      fixtures.parent('a', 'x1'),
      fixtures.parent('b', 'x1'),
      fixtures.parent('a', 'x2'),
      fixtures.parent('b', 'x2'),
      fixtures.parent('a', 'y1'),
      fixtures.parent('c', 'y1'),
      fixtures.parent('a', 'y2'),
      fixtures.parent('c', 'y2'),
    ],
  );
}

List<String> orderRow(
  FamilyGraph graph,
  List<String> ids, {
  Map<String, double> positions = const {},
}) {
  const resolver = FamilyGroupingResolver();

  return const FamilyRowOrderer().order(
    graph: graph,
    personIds: ids,
    previousPositions: positions,
    partnerGroups: resolver.resolvePartnerGroups(graph),
    parentalGroups: resolver.resolveParentalGroups(graph),
  );
}

bool adjacent(List<String> order, String first, String second) {
  final a = order.indexOf(first);
  final b = order.indexOf(second);

  return a >= 0 && b >= 0 && (a - b).abs() == 1;
}

void main() {
  const positioner = NodePositioner();
  const engine = TreeLayoutEngine();

  group('FamilyRowOrderer', () {
    test('handles an empty row', () {
      expect(orderRow(fixtures.graph(), []), isEmpty);
    });

    test('orders unrelated people deterministically', () {
      final graph = fixtures.graph(
        people: [
          for (final id in ['c', 'b', 'a']) fixtures.person(id),
        ],
      );

      expect(orderRow(graph, ['c', 'b', 'a']), ['a', 'b', 'c']);
    });

    test('groups children by identical parent sets', () {
      final order = orderRow(
        blendedGraph(),
        ['x1', 'y1', 'x2', 'y2'],
        positions: {'a': 100, 'b': 100, 'c': 100},
      );

      expect(order, ['x1', 'x2', 'y1', 'y2']);
    });

    test('uses parental groups when positions are unavailable', () {
      final order = orderRow(blendedGraph(), ['y2', 'x1', 'y1', 'x2']);

      expect(order, ['x1', 'x2', 'y1', 'y2']);
    });

    test('orders family branches by parent positions', () {
      final order = orderRow(
        blendedGraph(),
        ['x1', 'x2', 'y1', 'y2'],
        positions: {'a': 200, 'b': 400, 'c': 0},
      );

      expect(order, ['y1', 'y2', 'x1', 'x2']);
    });

    test('preserves adjacency for multiple partners', () {
      final order = orderRow(blendedGraph(), ['a', 'b', 'c']);

      expect(order[1], 'a');
      expect(adjacent(order, 'a', 'b'), isTrue);
      expect(adjacent(order, 'a', 'c'), isTrue);
    });

    test('ignores partners outside the current row', () {
      final order = orderRow(blendedGraph(), ['a', 'b']);

      expect(order.toSet(), {'a', 'b'});
      expect(order, hasLength(2));
    });

    test('returns immutable row ordering', () {
      final order = orderRow(blendedGraph(), ['a', 'b', 'c']);

      expect(() => order.clear(), throwsUnsupportedError);
    });

    test('groups siblings even with interleaved IDs', () {
      final graph = fixtures.graph(
        people: [
          for (final id in ['p1', 'p2', 'p3', 'a', 'b', 'c', 'd'])
            fixtures.person(id),
        ],
        parents: [
          fixtures.parent('p1', 'a'),
          fixtures.parent('p2', 'a'),
          fixtures.parent('p1', 'c'),
          fixtures.parent('p2', 'c'),
          fixtures.parent('p1', 'b'),
          fixtures.parent('p3', 'b'),
          fixtures.parent('p1', 'd'),
          fixtures.parent('p3', 'd'),
        ],
      );

      final order = orderRow(
        graph,
        ['a', 'b', 'c', 'd'],
        positions: {'p1': 100, 'p2': 100, 'p3': 100},
      );

      expect(order, ['a', 'c', 'b', 'd']);
    });

    test('handles single-parent groups', () {
      final graph = fixtures.graph(
        people: [
          for (final id in ['p', 'q', 'a', 'b', 'c']) fixtures.person(id),
        ],
        parents: [
          fixtures.parent('p', 'a'),
          fixtures.parent('p', 'c'),
          fixtures.parent('q', 'b'),
        ],
      );

      final order = orderRow(graph, ['a', 'b', 'c']);

      expect(adjacent(order, 'a', 'c'), isTrue);
    });

    test('preserves partner adjacency during group conflicts', () {
      final original = blendedGraph();

      final graph = fixtures.graph(
        people: original.people,
        parents: original.parentRelationships,
        partners: [
          ...original.partnerRelationships,
          fixtures.partner('x1', 'y1'),
        ],
      );

      final order = orderRow(graph, ['x1', 'x2', 'y1', 'y2']);

      expect(adjacent(order, 'x1', 'y1'), isTrue);
      expect(order.toSet(), {'x1', 'x2', 'y1', 'y2'});
      expect(order, hasLength(4));
    });
  });

  group('Blended family layout integration', () {
    test('positions every person exactly once', () {
      final result = positioner.position(blendedGraph());

      expect(result.nodeCount, 7);

      expect(result.nodes.map((node) => node.id).toSet(), hasLength(7));
    });

    test('keeps children in the correct generation', () {
      final layout = engine.layout(blendedGraph());

      for (final id in ['a', 'b', 'c']) {
        expect(layout.nodeById(id)!.generation, 0);
      }

      for (final id in ['x1', 'x2', 'y1', 'y2']) {
        expect(layout.nodeById(id)!.generation, 1);
      }
    });

    test('keeps children from each parental group together', () {
      final layout = engine.layout(blendedGraph());

      final children = layout.nodesInGeneration(1).toList()
        ..sort((a, b) => a.left.compareTo(b.left));

      final order = children.map((node) => node.id).toList();

      expect(adjacent(order, 'x1', 'x2'), isTrue);
      expect(adjacent(order, 'y1', 'y2'), isTrue);
    });

    test('preserves all explicit relationships', () {
      final layout = engine.layout(blendedGraph());

      expect(layout.parentChildEdges, hasLength(8));
      expect(layout.partnerEdges, hasLength(2));
      expect(layout.edgeCount, 10);
    });

    test('does not overlap nodes within a generation', () {
      final layout = engine.layout(blendedGraph());

      for (final generation in layout.generations) {
        final nodes = layout.nodesInGeneration(generation).toList()
          ..sort((a, b) => a.left.compareTo(b.left));

        for (var i = 1; i < nodes.length; i++) {
          expect(nodes[i].left, greaterThanOrEqualTo(nodes[i - 1].right));
        }
      }
    });

    test('supports biological and adoptive parent groups', () {
      final graph = fixtures.graph(
        people: [
          for (final id in ['a', 'b', 'x', 'y']) fixtures.person(id),
        ],
        parents: [
          fixtures.parent('a', 'x'),
          fixtures.parent('a', 'y'),
          fixtures.parent('b', 'x', type: ParentRelationshipType.adoptive),
          fixtures.parent('b', 'y', type: ParentRelationshipType.adoptive),
        ],
      );

      final layout = engine.layout(graph);

      expect(layout.nodeCount, 4);
      expect(layout.parentChildEdges, hasLength(4));

      expect(
        layout.parentChildEdges.where(
          (edge) =>
              edge.parentRelationship!.type == ParentRelationshipType.adoptive,
        ),
        hasLength(2),
      );
    });

    test('produces deterministic blended family layouts', () {
      final graph = blendedGraph();

      final reversed = fixtures.graph(
        people: graph.people.reversed.toList(),
        parents: graph.parentRelationships.reversed.toList(),
        partners: graph.partnerRelationships.reversed.toList(),
      );

      final first = engine.layout(graph);
      final second = engine.layout(reversed);

      for (final node in first.nodes) {
        expect(second.nodeById(node.id)!.position, node.position);
      }
    });

    test('does not classify blended families as ancestry cycles', () {
      final layout = engine.layout(blendedGraph());

      expect(layout.hasUnresolvedPeople, isFalse);
    });
  });
}
