import 'package:flutter_test/flutter_test.dart';

import 'package:famility/domain/entities/family_graph.dart';
import 'package:famility/domain/enums/partner_relationship_type.dart';
import 'package:famility/domain/tree_layout/generation_resolver.dart';
import 'package:famility/domain/tree_layout/tree_layout_engine.dart';

import 'generation_resolver_test.dart' as fixtures;

FamilyGraph cousinGraph({bool includeChild = false}) {
  return fixtures.graph(
    people: [
      for (final id in [
        'grandparent',
        'parent-a',
        'parent-b',
        'cousin-a',
        'cousin-b',
        if (includeChild) 'child',
      ])
        fixtures.person(id),
    ],
    parents: [
      fixtures.parent('grandparent', 'parent-a'),
      fixtures.parent('grandparent', 'parent-b'),
      fixtures.parent('parent-a', 'cousin-a'),
      fixtures.parent('parent-b', 'cousin-b'),
      if (includeChild) ...[
        fixtures.parent('cousin-a', 'child'),
        fixtures.parent('cousin-b', 'child'),
      ],
    ],
    partners: [fixtures.partner('cousin-a', 'cousin-b')],
  );
}

FamilyGraph partnerChainGraph() {
  return fixtures.graph(
    people: [
      for (final id in ['a', 'b', 'c', 'd', 'root']) fixtures.person(id),
    ],
    parents: [fixtures.parent('root', 'd')],
    partners: [
      fixtures.partner('a', 'b'),
      fixtures.partner('b', 'c'),
      fixtures.partner('c', 'd'),
    ],
  );
}

void main() {
  const resolver = GenerationResolver();
  const engine = TreeLayoutEngine();

  group('Complex generation resolution', () {
    test('places first cousins in the same generation', () {
      final result = resolver.resolve(cousinGraph());

      expect(result.generationOf('grandparent'), 0);
      expect(result.generationOf('parent-a'), 1);
      expect(result.generationOf('parent-b'), 1);
      expect(result.generationOf('cousin-a'), 2);
      expect(result.generationOf('cousin-b'), 2);
    });

    test('does not classify cousin marriage as an ancestry cycle', () {
      final result = resolver.resolve(cousinGraph());

      expect(result.hasUnresolvedPeople, isFalse);
      expect(result.unresolvedPersonIds, isEmpty);
    });

    test('preserves both ancestry branches after cousin marriage', () {
      final layout = engine.layout(cousinGraph());

      expect(layout.nodeCount, 5);
      expect(layout.parentChildEdges, hasLength(4));
      expect(layout.partnerEdges, hasLength(1));
      expect(layout.edgeCount, 5);
    });

    test('supports children of cousins without duplicated nodes', () {
      final layout = engine.layout(cousinGraph(includeChild: true));

      expect(layout.nodeCount, 6);
      expect(layout.nodes.map((node) => node.id).toSet(), hasLength(6));
      expect(layout.nodeById('child')!.generation, 3);

      expect(
        layout.parentChildEdges.where((edge) => edge.targetPersonId == 'child'),
        hasLength(2),
      );
    });

    test('aligns partners throughout a multi-pass partnership chain', () {
      final result = resolver.resolve(partnerChainGraph());

      for (final id in ['a', 'b', 'c', 'd']) {
        expect(result.generationOf(id), 1);
      }

      expect(result.generationOf('root'), 0);
    });

    test('supports longer partnership chains', () {
      final ids = List.generate(
        20,
        (index) => 'p${index.toString().padLeft(2, '0')}',
      );

      final graph = fixtures.graph(
        people: [
          fixtures.person('root'),
          for (final id in ids) fixtures.person(id),
        ],
        parents: [fixtures.parent('root', ids.last)],
        partners: [
          for (var i = 0; i < ids.length - 1; i++)
            fixtures.partner(ids[i], ids[i + 1]),
        ],
      );

      final result = resolver.resolve(graph);

      for (final id in ids) {
        expect(result.generationOf(id), 1);
      }

      expect(result.hasUnresolvedPeople, isFalse);
    });

    test('handles cycles consisting only of partner relationships', () {
      final graph = fixtures.graph(
        people: [
          for (final id in ['a', 'b', 'c', 'root']) fixtures.person(id),
        ],
        parents: [fixtures.parent('root', 'c')],
        partners: [
          fixtures.partner('a', 'b'),
          fixtures.partner('b', 'c'),
          fixtures.partner('c', 'a'),
        ],
      );

      final result = resolver.resolve(graph);

      expect(result.hasUnresolvedPeople, isFalse);

      for (final id in ['a', 'b', 'c']) {
        expect(result.generationOf(id), 1);
      }
    });

    test('preserves cross-generation partnerships when constrained', () {
      final graph = fixtures.graph(
        people: [
          for (final id in ['root', 'a', 'b', 'c']) fixtures.person(id),
        ],
        parents: [
          fixtures.parent('root', 'a'),
          fixtures.parent('root', 'b'),
          fixtures.parent('b', 'c'),
        ],
        partners: [fixtures.partner('a', 'c'), fixtures.partner('a', 'b')],
      );

      final result = resolver.resolve(graph);

      expect(result.generationOf('a'), 2);
      expect(result.generationOf('b'), 1);
      expect(result.generationOf('c'), 2);
      expect(result.hasUnresolvedPeople, isFalse);
    });

    test('preserves strict ordering between ancestors and descendants', () {
      final graph = fixtures.graph(
        people: [
          for (final id in ['a', 'b', 'c']) fixtures.person(id),
        ],
        parents: [fixtures.parent('a', 'b'), fixtures.parent('b', 'c')],
        partners: [fixtures.partner('a', 'c')],
      );

      final result = resolver.resolve(graph);

      expect(result.generations, {'a': 0, 'b': 1, 'c': 2});
    });

    test('reconsiders alignment after a blocking child moves', () {
      final graph = fixtures.graph(
        people: [
          for (final id in ['a', 'b', 'c', 'd', 'e', 'root'])
            fixtures.person(id),
        ],
        parents: [
          fixtures.parent('a', 'b'),
          fixtures.parent('root', 'c'),
          fixtures.parent('root', 'd'),
          fixtures.parent('d', 'e'),
        ],
        partners: [fixtures.partner('a', 'c'), fixtures.partner('b', 'e')],
      );

      final result = resolver.resolve(graph);

      expect(result.generationOf('a'), 1);
      expect(result.generationOf('b'), 2);
      expect(result.generationOf('c'), 1);
      expect(result.generationOf('e'), 2);
    });

    test('preserves historical partner relationships during alignment', () {
      final graph = fixtures.graph(
        people: [
          for (final id in ['root', 'a', 'b', 'c']) fixtures.person(id),
        ],
        parents: [fixtures.parent('root', 'c')],
        partners: [
          fixtures.partner('a', 'b', type: PartnerRelationshipType.divorced),
          fixtures.partner('b', 'c'),
        ],
      );

      final layout = engine.layout(graph);

      expect(layout.nodeById('a')!.generation, 1);
      expect(layout.nodeById('b')!.generation, 1);
      expect(layout.nodeById('c')!.generation, 1);

      expect(layout.partnerEdges, hasLength(2));

      expect(
        layout.partnerEdges.any(
          (edge) =>
              edge.partnerRelationship!.type ==
              PartnerRelationshipType.divorced,
        ),
        isTrue,
      );
    });

    test('does not propagate unresolved ancestry through partnerships', () {
      final graph = fixtures.graph(
        people: [
          for (final id in ['a', 'b', 'c']) fixtures.person(id),
        ],
        parents: [fixtures.parent('a', 'b'), fixtures.parent('b', 'a')],
        partners: [fixtures.partner('b', 'c')],
      );

      final result = resolver.resolve(graph);

      expect(result.unresolvedPersonIds, {'a', 'b'});
      expect(result.generationOf('c'), 0);
    });

    test('preserves every resolved parental generation constraint', () {
      final graph = cousinGraph(includeChild: true);
      final result = resolver.resolve(graph);

      for (final relationship in graph.parentRelationships) {
        expect(
          result.generationOf(relationship.childId)!,
          greaterThan(result.generationOf(relationship.parentId)!),
        );
      }
    });

    test('produces deterministic results with reversed input order', () {
      final graph = partnerChainGraph();

      final reversed = fixtures.graph(
        people: graph.people.reversed.toList(),
        parents: graph.parentRelationships.reversed.toList(),
        partners: graph.partnerRelationships.reversed.toList(),
      );

      final first = resolver.resolve(graph);
      final second = resolver.resolve(reversed);

      expect(first.generations, second.generations);
      expect(first.unresolvedPersonIds, second.unresolvedPersonIds);
    });

    test('routes constrained cross-generation partnerships', () {
      final graph = fixtures.graph(
        people: [
          for (final id in ['root', 'a', 'b', 'c']) fixtures.person(id),
        ],
        parents: [
          fixtures.parent('root', 'a'),
          fixtures.parent('root', 'b'),
          fixtures.parent('b', 'c'),
        ],
        partners: [fixtures.partner('a', 'c'), fixtures.partner('a', 'b')],
      );

      final layout = engine.layout(graph);

      expect(layout.nodeCount, 4);
      expect(layout.parentChildEdges, hasLength(3));
      expect(layout.partnerEdges, hasLength(2));

      final crossGenerationEdges = layout.partnerEdges.where(
        (edge) =>
            layout.nodeById(edge.sourcePersonId)!.generation !=
            layout.nodeById(edge.targetPersonId)!.generation,
      );

      expect(crossGenerationEdges, isNotEmpty);

      for (final edge in crossGenerationEdges) {
        expect(edge.isRouted, isTrue);
      }

      expect(layout.hasUnresolvedPeople, isFalse);
    });
  });
}
