import 'package:flutter_test/flutter_test.dart';

import 'package:famility/domain/enums/parent_relationship_type.dart';
import 'package:famility/domain/enums/partner_relationship_type.dart';
import 'package:famility/domain/tree_layout/tree_layout.dart';
import 'package:famility/domain/tree_layout/tree_layout_engine.dart';
import 'package:famility/domain/tree_layout/tree_layout_options.dart';

import 'generation_resolver_test.dart' as fixtures;

void verifyLayoutIntegrity(TreeLayout layout) {
  final ids = layout.nodes.map((node) => node.id).toSet();

  expect(ids.length, layout.nodeCount);

  expect(layout.width.isFinite, isTrue);
  expect(layout.height.isFinite, isTrue);

  expect(layout.width, greaterThanOrEqualTo(0));
  expect(layout.height, greaterThanOrEqualTo(0));

  for (final node in layout.nodes) {
    expect(node.left.isFinite, isTrue);
    expect(node.top.isFinite, isTrue);

    expect(node.left, greaterThanOrEqualTo(0));
    expect(node.top, greaterThanOrEqualTo(0));

    expect(node.right, lessThanOrEqualTo(layout.width + 0.000001));

    expect(node.bottom, lessThanOrEqualTo(layout.height + 0.000001));

    expect(layout.nodeById(node.id), node);

    expect(layout.nodesInGeneration(node.generation), contains(node));
  }

  for (var i = 0; i < layout.nodes.length; i++) {
    final first = layout.nodes[i];

    for (var j = i + 1; j < layout.nodes.length; j++) {
      final second = layout.nodes[j];

      final overlaps =
          first.left < second.right - 0.000001 &&
          first.right > second.left + 0.000001 &&
          first.top < second.bottom - 0.000001 &&
          first.bottom > second.top + 0.000001;

      expect(overlaps, isFalse, reason: '${first.id} overlaps ${second.id}');
    }
  }

  final edgeIds = <String>{};

  for (final edge in layout.edges) {
    expect(edgeIds.add(edge.id), isTrue);

    expect(ids, contains(edge.sourcePersonId));
    expect(ids, contains(edge.targetPersonId));

    expect(edge.sourcePersonId, isNot(edge.targetPersonId));

    expect(edge.isRouted, isTrue);

    expect(layout.edgesForPerson(edge.sourcePersonId), contains(edge));

    expect(layout.edgesForPerson(edge.targetPersonId), contains(edge));

    for (final point in edge.points) {
      expect(point.x.isFinite, isTrue);
      expect(point.y.isFinite, isTrue);

      expect(point.x, greaterThanOrEqualTo(0));
      expect(point.y, greaterThanOrEqualTo(0));

      expect(point.x, lessThanOrEqualTo(layout.width + 0.000001));

      expect(point.y, lessThanOrEqualTo(layout.height + 0.000001));
    }

    for (var i = 1; i < edge.points.length; i++) {
      final previous = edge.points[i - 1];
      final current = edge.points[i];

      expect(
        previous.x == current.x || previous.y == current.y,
        isTrue,
        reason: 'Non-orthogonal edge: ${edge.id}',
      );
    }

    if (edge.isParentChild &&
        !layout.isUnresolved(edge.sourcePersonId) &&
        !layout.isUnresolved(edge.targetPersonId)) {
      final parent = layout.nodeById(edge.sourcePersonId)!;

      final child = layout.nodeById(edge.targetPersonId)!;

      expect(child.generation, greaterThan(parent.generation));
    }
  }
}

void main() {
  const engine = TreeLayoutEngine();

  group('TreeLayoutEngine', () {
    test('creates an empty layout', () {
      final layout = engine.layout(fixtures.graph());

      expect(layout.familyId, 'family-1');
      expect(layout.isEmpty, isTrue);
      expect(layout.nodeCount, 0);
      expect(layout.edgeCount, 0);
      expect(layout.width, 0);
      expect(layout.height, 0);
      expect(layout.generationCount, 0);
      expect(layout.minGeneration, isNull);
      expect(layout.maxGeneration, isNull);

      verifyLayoutIntegrity(layout);
    });

    test('creates a layout for one person', () {
      final layout = engine.layout(
        fixtures.graph(people: [fixtures.person('p1')]),
      );

      expect(layout.nodeCount, 1);
      expect(layout.edgeCount, 0);
      expect(layout.generationCount, 1);
      expect(layout.containsPerson('p1'), isTrue);

      verifyLayoutIntegrity(layout);
    });

    test('lays out a nuclear family', () {
      final layout = engine.layout(
        fixtures.graph(
          people: [
            fixtures.person('father'),
            fixtures.person('mother'),
            fixtures.person('child1'),
            fixtures.person('child2'),
          ],
          parents: [
            fixtures.parent('father', 'child1'),
            fixtures.parent('mother', 'child1'),
            fixtures.parent('father', 'child2'),
            fixtures.parent('mother', 'child2'),
          ],
          partners: [fixtures.partner('father', 'mother')],
        ),
      );

      expect(layout.nodeCount, 4);
      expect(layout.edgeCount, 5);
      expect(layout.parentChildEdges, hasLength(4));
      expect(layout.partnerEdges, hasLength(1));
      expect(layout.generationCount, 2);

      expect(layout.nodesInGeneration(0), hasLength(2));

      expect(layout.nodesInGeneration(1), hasLength(2));

      verifyLayoutIntegrity(layout);
    });

    test('lays out four generations', () {
      final layout = engine.layout(
        fixtures.graph(
          people: [
            fixtures.person('great-grandparent'),
            fixtures.person('grandparent'),
            fixtures.person('parent'),
            fixtures.person('child'),
          ],
          parents: [
            fixtures.parent('great-grandparent', 'grandparent'),
            fixtures.parent('grandparent', 'parent'),
            fixtures.parent('parent', 'child'),
          ],
        ),
      );

      expect(layout.nodeCount, 4);
      expect(layout.edgeCount, 3);
      expect(layout.generationCount, 4);
      expect(layout.minGeneration, 0);
      expect(layout.maxGeneration, 3);

      verifyLayoutIntegrity(layout);
    });

    test('supports half-siblings', () {
      final layout = engine.layout(
        fixtures.graph(
          people: [
            fixtures.person('father'),
            fixtures.person('mother1'),
            fixtures.person('mother2'),
            fixtures.person('child1'),
            fixtures.person('child2'),
          ],
          parents: [
            fixtures.parent('father', 'child1'),
            fixtures.parent('mother1', 'child1'),
            fixtures.parent('father', 'child2'),
            fixtures.parent('mother2', 'child2'),
          ],
          partners: [
            fixtures.partner(
              'father',
              'mother1',
              type: PartnerRelationshipType.divorced,
            ),
            fixtures.partner('father', 'mother2'),
          ],
        ),
      );

      expect(layout.nodeCount, 5);
      expect(layout.edgeCount, 6);

      expect(
        layout.nodeById('child1')!.generation,
        layout.nodeById('child2')!.generation,
      );

      expect(layout.edgesForPerson('father'), hasLength(4));

      verifyLayoutIntegrity(layout);
    });

    test('supports multiple marriages', () {
      final layout = engine.layout(
        fixtures.graph(
          people: [
            fixtures.person('person'),
            fixtures.person('partner1'),
            fixtures.person('partner2'),
            fixtures.person('partner3'),
          ],
          partners: [
            fixtures.partner(
              'person',
              'partner1',
              type: PartnerRelationshipType.divorced,
            ),
            fixtures.partner(
              'person',
              'partner2',
              type: PartnerRelationshipType.widowed,
            ),
            fixtures.partner('person', 'partner3'),
          ],
        ),
      );

      expect(layout.nodeCount, 4);
      expect(layout.partnerEdges, hasLength(3));

      expect(
        layout.partnerEdges.map((edge) => edge.partnerRelationship!.type),
        unorderedEquals([
          PartnerRelationshipType.divorced,
          PartnerRelationshipType.widowed,
          PartnerRelationshipType.marriage,
        ]),
      );

      verifyLayoutIntegrity(layout);
    });

    test('supports cousin marriages', () {
      final layout = engine.layout(
        fixtures.graph(
          people: [
            fixtures.person('grandparent'),
            fixtures.person('parent1'),
            fixtures.person('parent2'),
            fixtures.person('cousin1'),
            fixtures.person('cousin2'),
            fixtures.person('child'),
          ],
          parents: [
            fixtures.parent('grandparent', 'parent1'),
            fixtures.parent('grandparent', 'parent2'),
            fixtures.parent('parent1', 'cousin1'),
            fixtures.parent('parent2', 'cousin2'),
            fixtures.parent('cousin1', 'child'),
            fixtures.parent('cousin2', 'child'),
          ],
          partners: [fixtures.partner('cousin1', 'cousin2')],
        ),
      );

      expect(layout.nodeCount, 6);
      expect(layout.edgeCount, 7);
      expect(layout.generationCount, 4);

      expect(
        layout.nodeById('cousin1')!.generation,
        layout.nodeById('cousin2')!.generation,
      );

      expect(layout.hasUnresolvedPeople, isFalse);

      verifyLayoutIntegrity(layout);
    });

    test('preserves adoptive and step relationships', () {
      final layout = engine.layout(
        fixtures.graph(
          people: [
            fixtures.person('biological'),
            fixtures.person('adoptive'),
            fixtures.person('step'),
            fixtures.person('child'),
          ],
          parents: [
            fixtures.parent('biological', 'child'),
            fixtures.parent(
              'adoptive',
              'child',
              type: ParentRelationshipType.adoptive,
            ),
            fixtures.parent('step', 'child', type: ParentRelationshipType.step),
          ],
        ),
      );

      expect(layout.nodeCount, 4);
      expect(layout.parentChildEdges, hasLength(3));

      expect(
        layout.parentChildEdges.map((edge) => edge.parentRelationship!.type),
        unorderedEquals([
          ParentRelationshipType.biological,
          ParentRelationshipType.adoptive,
          ParentRelationshipType.step,
        ]),
      );

      verifyLayoutIntegrity(layout);
    });

    test('preserves unknown-person placeholders', () {
      final layout = engine.layout(
        fixtures.graph(
          people: [fixtures.person('unknown-parent'), fixtures.person('child')],
          parents: [fixtures.parent('unknown-parent', 'child')],
        ),
      );

      final unknown = layout.nodeById('unknown-parent')!;

      expect(unknown.person.isUnknownPerson, isTrue);
      expect(layout.nodeCount, 2);
      expect(layout.edgeCount, 1);

      verifyLayoutIntegrity(layout);
    });

    test('separates disconnected family branches', () {
      const options = TreeLayoutOptions();

      final layout = engine.layout(
        fixtures.graph(
          people: [
            fixtures.person('a1'),
            fixtures.person('a2'),
            fixtures.person('b1'),
            fixtures.person('b2'),
          ],
          parents: [fixtures.parent('a1', 'a2'), fixtures.parent('b1', 'b2')],
        ),
        options: options,
      );

      final first = layout.nodeById('a1')!;
      final second = layout.nodeById('b1')!;

      expect(
        second.left - first.right,
        greaterThanOrEqualTo(options.componentSpacing),
      );

      verifyLayoutIntegrity(layout);
    });

    test('excludes deleted people and relationships', () {
      final layout = engine.layout(
        fixtures.graph(
          people: [
            fixtures.person('p1'),
            fixtures.person('p2'),
            fixtures.person('deleted', deletedAt: fixtures.now),
          ],
          parents: [
            fixtures.parent('p1', 'deleted'),
            fixtures.parent('p1', 'p2', deletedAt: fixtures.now),
          ],
        ),
      );

      expect(layout.nodeCount, 2);
      expect(layout.edgeCount, 0);
      expect(layout.containsPerson('deleted'), isFalse);

      verifyLayoutIntegrity(layout);
    });

    test('ignores missing relationship endpoints', () {
      final layout = engine.layout(
        fixtures.graph(
          people: [fixtures.person('p1')],
          parents: [fixtures.parent('p1', 'missing')],
          partners: [fixtures.partner('missing', 'p1')],
        ),
      );

      expect(layout.nodeCount, 1);
      expect(layout.edgeCount, 0);

      verifyLayoutIntegrity(layout);
    });

    test('handles circular ancestry safely', () {
      final layout = engine.layout(
        fixtures.graph(
          people: [
            fixtures.person('p1'),
            fixtures.person('p2'),
            fixtures.person('p3'),
          ],
          parents: [
            fixtures.parent('p1', 'p2'),
            fixtures.parent('p2', 'p3'),
            fixtures.parent('p3', 'p1'),
          ],
        ),
      );

      expect(layout.nodeCount, 3);
      expect(layout.edgeCount, 3);
      expect(layout.hasUnresolvedPeople, isTrue);

      expect(layout.unresolvedPersonIds, unorderedEquals(['p1', 'p2', 'p3']));

      verifyLayoutIntegrity(layout);
    });

    test('supports cross-generation partnerships', () {
      final layout = engine.layout(
        fixtures.graph(
          people: [
            fixtures.person('a'),
            fixtures.person('b'),
            fixtures.person('c'),
            fixtures.person('d'),
          ],
          parents: [
            fixtures.parent('a', 'b'),
            fixtures.parent('b', 'c'),
            fixtures.parent('c', 'd'),
          ],
          partners: [fixtures.partner('a', 'd')],
        ),
      );

      expect(layout.nodeCount, 4);
      expect(layout.partnerEdges, hasLength(1));
      expect(layout.generationCount, 4);
      expect(layout.hasUnresolvedPeople, isFalse);

      verifyLayoutIntegrity(layout);
    });

    test('respects custom layout options', () {
      const options = TreeLayoutOptions(
        nodeWidth: 220,
        nodeHeight: 110,
        horizontalSpacing: 60,
        verticalSpacing: 140,
        partnerSpacing: 40,
        componentSpacing: 150,
        padding: 50,
      );

      final layout = engine.layout(
        fixtures.graph(
          people: [fixtures.person('p1'), fixtures.person('p2')],
          parents: [fixtures.parent('p1', 'p2')],
        ),
        options: options,
      );

      expect(layout.width, 320);
      expect(layout.height, 460);

      for (final node in layout.nodes) {
        expect(node.width, 220);
        expect(node.height, 110);
      }

      verifyLayoutIntegrity(layout);
    });

    test('lays out a family with 100 people', () {
      final layout = engine.layout(
        fixtures.graph(
          people: List.generate(100, (index) => fixtures.person('p$index')),
          parents: [
            for (var i = 1; i < 100; i++)
              fixtures.parent('p${(i - 1) ~/ 2}', 'p$i'),
          ],
        ),
      );

      expect(layout.nodeCount, 100);
      expect(layout.edgeCount, 99);
      expect(layout.generationCount, 7);
      expect(layout.hasUnresolvedPeople, isFalse);

      verifyLayoutIntegrity(layout);
    });

    test('produces deterministic complete layouts', () {
      final people = [
        fixtures.person('p1'),
        fixtures.person('p2'),
        fixtures.person('p3'),
      ];

      final parents = [
        fixtures.parent('p1', 'p3'),
        fixtures.parent('p2', 'p3'),
      ];

      final partners = [fixtures.partner('p1', 'p2')];

      final first = engine.layout(
        fixtures.graph(people: people, parents: parents, partners: partners),
      );

      final second = engine.layout(
        fixtures.graph(
          people: people.reversed.toList(),
          parents: parents.reversed.toList(),
          partners: partners.reversed.toList(),
        ),
      );

      expect(first.width, second.width);
      expect(first.height, second.height);

      expect(
        first.nodes.map((node) => node.id),
        orderedEquals(second.nodes.map((node) => node.id)),
      );

      for (final node in first.nodes) {
        expect(second.nodeById(node.id)!.position, node.position);
      }

      expect(
        first.edges.map((edge) => edge.id),
        orderedEquals(second.edges.map((edge) => edge.id)),
      );

      for (var i = 0; i < first.edges.length; i++) {
        expect(first.edges[i].points, second.edges[i].points);
      }

      verifyLayoutIntegrity(first);
      verifyLayoutIntegrity(second);
    });

    test('provides correct indexed lookups', () {
      final layout = engine.layout(
        fixtures.graph(
          people: [fixtures.person('p1'), fixtures.person('p2')],
          parents: [fixtures.parent('p1', 'p2')],
        ),
      );

      expect(layout.nodeById('missing'), isNull);
      expect(layout.containsPerson('missing'), isFalse);
      expect(layout.edgesForPerson('missing'), isEmpty);
      expect(layout.nodesInGeneration(100), isEmpty);

      expect(layout.edgesForPerson('p1'), hasLength(1));
      expect(layout.edgesForPerson('p2'), hasLength(1));

      expect(layout.generations, [0, 1]);

      verifyLayoutIntegrity(layout);
    });

    test('protects layout collections from mutation', () {
      final layout = engine.layout(
        fixtures.graph(
          people: [fixtures.person('p1'), fixtures.person('p2')],
          parents: [fixtures.parent('p1', 'p2')],
        ),
      );

      expect(() => layout.nodes.clear(), throwsUnsupportedError);

      expect(() => layout.edges.clear(), throwsUnsupportedError);

      expect(() => layout.generations.clear(), throwsUnsupportedError);

      expect(() => layout.nodesInGeneration(0).clear(), throwsUnsupportedError);

      expect(() => layout.edgesForPerson('p1').clear(), throwsUnsupportedError);

      expect(() => layout.parentChildEdges.clear(), throwsUnsupportedError);

      expect(
        () => layout.unresolvedPersonIds.add('p1'),
        throwsUnsupportedError,
      );
    });
  });
}
