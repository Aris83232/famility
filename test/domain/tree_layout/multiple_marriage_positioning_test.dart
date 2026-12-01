import 'package:flutter_test/flutter_test.dart';

import 'package:famility/domain/enums/partner_relationship_type.dart';
import 'package:famility/domain/tree_layout/node_positioner.dart';
import 'package:famility/domain/tree_layout/node_positioning_result.dart';
import 'package:famility/domain/tree_layout/tree_layout_engine.dart';
import 'package:famility/domain/tree_layout/tree_layout_options.dart';

import 'generation_resolver_test.dart' as fixtures;

List<String> rowOrder(NodePositioningResult result, int generation) {
  final nodes =
      result.nodes.where((node) => node.generation == generation).toList()
        ..sort((a, b) => a.left.compareTo(b.left));

  return nodes.map((node) => node.id).toList();
}

bool areAdjacent(List<String> order, String first, String second) {
  final firstIndex = order.indexOf(first);
  final secondIndex = order.indexOf(second);

  return firstIndex >= 0 &&
      secondIndex >= 0 &&
      (firstIndex - secondIndex).abs() == 1;
}

void main() {
  const positioner = NodePositioner();
  const engine = TreeLayoutEngine();

  group('Multiple marriage positioning', () {
    test('centers a person between two partners', () {
      final graph = fixtures.graph(
        people: [
          for (final id in ['a', 'b', 'c']) fixtures.person(id),
        ],
        partners: [fixtures.partner('a', 'b'), fixtures.partner('a', 'c')],
      );

      final result = positioner.position(graph);
      final order = rowOrder(result, 0);

      expect(order[1], 'a');
      expect(areAdjacent(order, 'a', 'b'), isTrue);
      expect(areAdjacent(order, 'a', 'c'), isTrue);
    });

    test('works when shared partner has the last ID', () {
      final graph = fixtures.graph(
        people: [
          for (final id in ['a', 'b', 'z']) fixtures.person(id),
        ],
        partners: [fixtures.partner('z', 'a'), fixtures.partner('z', 'b')],
      );

      final order = rowOrder(positioner.position(graph), 0);

      expect(order[1], 'z');
    });

    test('preserves normal two-person partner ordering', () {
      final graph = fixtures.graph(
        people: [fixtures.person('a'), fixtures.person('b')],
        partners: [fixtures.partner('a', 'b')],
      );

      expect(rowOrder(positioner.position(graph), 0), ['a', 'b']);
    });

    test('supports three partners without duplication', () {
      final graph = fixtures.graph(
        people: [
          for (final id in ['a', 'b', 'c', 'd']) fixtures.person(id),
        ],
        partners: [
          fixtures.partner('a', 'b'),
          fixtures.partner('a', 'c'),
          fixtures.partner('a', 'd'),
        ],
      );

      final result = positioner.position(graph);
      final order = rowOrder(result, 0);

      final adjacentPartners = [
        'b',
        'c',
        'd',
      ].where((id) => areAdjacent(order, 'a', id));

      expect(result.nodeCount, 4);
      expect(order.toSet(), {'a', 'b', 'c', 'd'});
      expect(adjacentPartners, hasLength(2));
    });

    test('supports five partners', () {
      final ids = ['a', 'b', 'c', 'd', 'e', 'f'];

      final graph = fixtures.graph(
        people: ids.map(fixtures.person).toList(),
        partners: [for (final id in ids.skip(1)) fixtures.partner('a', id)],
      );

      final layout = engine.layout(graph);

      expect(layout.nodeCount, 6);
      expect(layout.partnerEdges, hasLength(5));
      expect(layout.nodes.map((node) => node.id).toSet(), ids.toSet());
    });

    test('preserves current and former partners', () {
      final graph = fixtures.graph(
        people: [
          for (final id in ['a', 'b', 'c']) fixtures.person(id),
        ],
        partners: [
          fixtures.partner('a', 'b', type: PartnerRelationshipType.divorced),
          fixtures.partner('a', 'c'),
        ],
      );

      final layout = engine.layout(graph);

      expect(layout.partnerEdges, hasLength(2));

      expect(
        layout.partnerEdges
            .map((edge) => edge.partnerRelationship!.type)
            .toSet(),
        {PartnerRelationshipType.divorced, PartnerRelationshipType.marriage},
      );
    });

    test('keeps partner chains adjacent', () {
      final graph = fixtures.graph(
        people: [
          for (final id in ['a', 'b', 'c', 'd']) fixtures.person(id),
        ],
        partners: [
          fixtures.partner('a', 'b'),
          fixtures.partner('b', 'c'),
          fixtures.partner('c', 'd'),
        ],
      );

      final order = rowOrder(positioner.position(graph), 0);

      expect(areAdjacent(order, 'a', 'b'), isTrue);
      expect(areAdjacent(order, 'b', 'c'), isTrue);
      expect(areAdjacent(order, 'c', 'd'), isTrue);
    });

    test('handles circular partner networks', () {
      final graph = fixtures.graph(
        people: [
          for (final id in ['a', 'b', 'c']) fixtures.person(id),
        ],
        partners: [
          fixtures.partner('a', 'b'),
          fixtures.partner('b', 'c'),
          fixtures.partner('c', 'a'),
        ],
      );

      final layout = engine.layout(graph);

      expect(layout.nodeCount, 3);
      expect(layout.partnerEdges, hasLength(3));
      expect(layout.hasUnresolvedPeople, isFalse);
    });

    test('does not duplicate nodes for repeated partner pairs', () {
      final graph = fixtures.graph(
        people: [fixtures.person('a'), fixtures.person('b')],
        partners: [fixtures.partner('a', 'b'), fixtures.partner('b', 'a')],
      );

      final layout = engine.layout(graph);

      expect(layout.nodeCount, 2);
      expect(layout.partnerEdges, hasLength(2));
    });

    test('keeps children below their recorded parents', () {
      final graph = fixtures.graph(
        people: [
          for (final id in ['a', 'b', 'c', 'x', 'y']) fixtures.person(id),
        ],
        partners: [fixtures.partner('a', 'b'), fixtures.partner('a', 'c')],
        parents: [
          fixtures.parent('a', 'x'),
          fixtures.parent('b', 'x'),
          fixtures.parent('a', 'y'),
          fixtures.parent('c', 'y'),
        ],
      );

      final layout = engine.layout(graph);

      expect(layout.nodeCount, 5);
      expect(layout.parentChildEdges, hasLength(4));

      for (final edge in layout.parentChildEdges) {
        final parent = layout.nodeById(edge.sourcePersonId)!;
        final child = layout.nodeById(edge.targetPersonId)!;

        expect(child.top, greaterThan(parent.bottom));
      }
    });

    test('preserves cross-generation partners', () {
      final graph = fixtures.graph(
        people: [
          for (final id in ['a', 'b', 'c']) fixtures.person(id),
        ],
        parents: [fixtures.parent('a', 'b'), fixtures.parent('b', 'c')],
        partners: [fixtures.partner('a', 'c')],
      );

      final layout = engine.layout(graph);

      expect(layout.nodeCount, 3);
      expect(layout.partnerEdges, hasLength(1));
      expect(layout.partnerEdges.single.isRouted, isTrue);

      expect(
        layout.nodeById('a')!.generation,
        isNot(layout.nodeById('c')!.generation),
      );
    });

    test('uses partner spacing on both sides', () {
      const options = TreeLayoutOptions(partnerSpacing: 18);

      final graph = fixtures.graph(
        people: [
          for (final id in ['a', 'b', 'c']) fixtures.person(id),
        ],
        partners: [fixtures.partner('a', 'b'), fixtures.partner('a', 'c')],
      );

      final result = positioner.position(graph, options: options);

      final nodes = result.nodes.toList()
        ..sort((a, b) => a.left.compareTo(b.left));

      expect(nodes[1].id, 'a');

      expect(nodes[1].left - nodes[0].right, options.partnerSpacing);

      expect(nodes[2].left - nodes[1].right, options.partnerSpacing);
    });

    test('produces deterministic positions', () {
      final people = [
        for (final id in ['a', 'b', 'c', 'd']) fixtures.person(id),
      ];

      final partners = [
        fixtures.partner('a', 'b'),
        fixtures.partner('a', 'c'),
        fixtures.partner('a', 'd'),
      ];

      final first = positioner.position(
        fixtures.graph(people: people, partners: partners),
      );

      final second = positioner.position(
        fixtures.graph(
          people: people.reversed.toList(),
          partners: partners.reversed.toList(),
        ),
      );

      for (final node in first.nodes) {
        expect(second.nodeById(node.id)!.position, node.position);
      }
    });

    test('prevents overlapping partner nodes', () {
      final ids = [for (var i = 0; i < 20; i++) 'p$i'];

      final graph = fixtures.graph(
        people: ids.map(fixtures.person).toList(),
        partners: [for (final id in ids.skip(1)) fixtures.partner('p0', id)],
      );

      final result = positioner.position(graph);

      final nodes = result.nodes.toList()
        ..sort((a, b) => a.left.compareTo(b.left));

      expect(nodes, hasLength(20));

      for (var i = 1; i < nodes.length; i++) {
        expect(nodes[i].left, greaterThanOrEqualTo(nodes[i - 1].right));
      }
    });

    test('routes both partners directly for two marriages', () {
      final graph = fixtures.graph(
        people: [
          for (final id in ['a', 'b', 'c']) fixtures.person(id),
        ],
        partners: [fixtures.partner('a', 'b'), fixtures.partner('a', 'c')],
      );

      final layout = engine.layout(graph);

      expect(layout.partnerEdges, hasLength(2));

      for (final edge in layout.partnerEdges) {
        expect(edge.points, hasLength(2));
        expect(edge.points.first.y, edge.points.last.y);
      }
    });
  });
}
