import 'package:flutter_test/flutter_test.dart';

import 'package:famility/domain/enums/parent_relationship_type.dart';
import 'package:famility/domain/tree_layout/tree_layout_engine.dart';

import 'generation_resolver_test.dart' as fixtures;

void main() {
  const engine = TreeLayoutEngine();

  group('Complex parentage layout', () {
    test('preserves biological and adoptive parents', () {
      final graph = fixtures.graph(
        people: [
          for (final id in ['bio', 'adoptive', 'child']) fixtures.person(id),
        ],
        parents: [
          fixtures.parent('bio', 'child'),
          fixtures.parent(
            'adoptive',
            'child',
            type: ParentRelationshipType.adoptive,
          ),
        ],
      );

      final layout = engine.layout(graph);

      expect(layout.nodeCount, 3);
      expect(layout.parentChildEdges, hasLength(2));

      expect(
        layout.parentChildEdges
            .map((edge) => edge.parentRelationship!.type)
            .toSet(),
        {ParentRelationshipType.biological, ParentRelationshipType.adoptive},
      );
    });

    test('preserves more than two recorded parents', () {
      final graph = fixtures.graph(
        people: [
          for (final id in ['p1', 'p2', 'p3', 'p4', 'child'])
            fixtures.person(id),
        ],
        parents: [
          fixtures.parent('p1', 'child'),
          fixtures.parent('p2', 'child'),
          fixtures.parent('p3', 'child', type: ParentRelationshipType.adoptive),
          fixtures.parent('p4', 'child', type: ParentRelationshipType.step),
        ],
      );

      final layout = engine.layout(graph);

      expect(layout.nodeCount, 5);
      expect(layout.parentChildEdges, hasLength(4));

      expect(
        layout.parentChildEdges.every((edge) => edge.targetPersonId == 'child'),
        isTrue,
      );

      expect(layout.hasUnresolvedPeople, isFalse);
    });

    test('preserves all four parental relationship types', () {
      final types = ParentRelationshipType.values;

      final graph = fixtures.graph(
        people: [
          fixtures.person('child'),
          for (final type in types) fixtures.person(type.name),
        ],
        parents: [
          for (final type in types)
            fixtures.parent(type.name, 'child', type: type),
        ],
      );

      final layout = engine.layout(graph);

      expect(layout.parentChildEdges, hasLength(4));

      expect(
        layout.parentChildEdges
            .map((edge) => edge.parentRelationship!.type)
            .toSet(),
        types.toSet(),
      );
    });

    test('does not infer step parentage from partnership', () {
      final graph = fixtures.graph(
        people: [
          for (final id in ['parent', 'partner', 'child']) fixtures.person(id),
        ],
        parents: [fixtures.parent('parent', 'child')],
        partners: [fixtures.partner('parent', 'partner')],
      );

      final layout = engine.layout(graph);

      expect(layout.parentChildEdges, hasLength(1));
      expect(layout.partnerEdges, hasLength(1));

      expect(layout.parentChildEdges.single.sourcePersonId, 'parent');
    });

    test('does not infer partnership from shared parentage', () {
      final graph = fixtures.graph(
        people: [
          for (final id in ['p1', 'p2', 'child']) fixtures.person(id),
        ],
        parents: [
          fixtures.parent('p1', 'child'),
          fixtures.parent('p2', 'child', type: ParentRelationshipType.adoptive),
        ],
      );

      final layout = engine.layout(graph);

      expect(layout.parentChildEdges, hasLength(2));
      expect(layout.partnerEdges, isEmpty);
    });

    test('preserves explicit step relationships', () {
      final graph = fixtures.graph(
        people: [
          for (final id in ['parent', 'step', 'child']) fixtures.person(id),
        ],
        parents: [
          fixtures.parent('parent', 'child'),
          fixtures.parent('step', 'child', type: ParentRelationshipType.step),
        ],
        partners: [fixtures.partner('parent', 'step')],
      );

      final layout = engine.layout(graph);

      expect(layout.edgeCount, 3);

      final stepEdge = layout.parentChildEdges.singleWhere(
        (edge) => edge.parentRelationship!.type == ParentRelationshipType.step,
      );

      expect(stepEdge.sourcePersonId, 'step');
      expect(stepEdge.targetPersonId, 'child');
      expect(stepEdge.isRouted, isTrue);
    });

    test('excludes deleted parental relationships', () {
      final graph = fixtures.graph(
        people: [
          for (final id in ['parent', 'former', 'child']) fixtures.person(id),
        ],
        parents: [
          fixtures.parent('parent', 'child'),
          fixtures.parent(
            'former',
            'child',
            type: ParentRelationshipType.adoptive,
            deletedAt: DateTime.utc(2026, 1, 1),
          ),
        ],
      );

      final layout = engine.layout(graph);

      expect(layout.parentChildEdges, hasLength(1));

      expect(layout.parentChildEdges.single.sourcePersonId, 'parent');
    });

    test('excludes relationships with missing endpoints', () {
      final graph = fixtures.graph(
        people: [fixtures.person('parent'), fixtures.person('child')],
        parents: [
          fixtures.parent('parent', 'child'),
          fixtures.parent(
            'missing',
            'child',
            type: ParentRelationshipType.adoptive,
          ),
        ],
      );

      final layout = engine.layout(graph);

      expect(layout.nodeCount, 2);
      expect(layout.parentChildEdges, hasLength(1));
    });

    test('routes every mixed parentage connection', () {
      final graph = fixtures.graph(
        people: [
          fixtures.person('child'),
          for (final type in ParentRelationshipType.values)
            fixtures.person(type.name),
        ],
        parents: [
          for (final type in ParentRelationshipType.values)
            fixtures.parent(type.name, 'child', type: type),
        ],
      );

      final layout = engine.layout(graph);

      for (final edge in layout.parentChildEdges) {
        expect(edge.isRouted, isTrue);

        for (final point in edge.points) {
          expect(point.x.isFinite, isTrue);
          expect(point.y.isFinite, isTrue);
          expect(point.x, greaterThanOrEqualTo(0));
          expect(point.y, greaterThanOrEqualTo(0));
          expect(point.x, lessThanOrEqualTo(layout.width));
          expect(point.y, lessThanOrEqualTo(layout.height));
        }
      }
    });

    test('produces deterministic mixed parentage layouts', () {
      final graph = fixtures.graph(
        people: [
          for (final id in ['a', 'b', 'c', 'x', 'y']) fixtures.person(id),
        ],
        parents: [
          fixtures.parent('a', 'x'),
          fixtures.parent('b', 'x', type: ParentRelationshipType.adoptive),
          fixtures.parent('a', 'y'),
          fixtures.parent('c', 'y', type: ParentRelationshipType.step),
        ],
        partners: [fixtures.partner('a', 'b'), fixtures.partner('a', 'c')],
      );

      final reversed = fixtures.graph(
        people: graph.people.reversed.toList(),
        parents: graph.parentRelationships.reversed.toList(),
        partners: graph.partnerRelationships.reversed.toList(),
      );

      final first = engine.layout(graph);
      final second = engine.layout(reversed);

      expect(first.nodeCount, second.nodeCount);
      expect(first.edgeCount, second.edgeCount);

      for (final node in first.nodes) {
        expect(second.nodeById(node.id)!.position, node.position);
      }
    });
  });
}
