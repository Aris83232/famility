import 'package:flutter_test/flutter_test.dart';

import 'package:famility/domain/tree_layout/node_positioner.dart';
import 'package:famility/domain/tree_layout/tree_layout_options.dart';
import 'package:famility/domain/tree_layout/tree_node.dart';
import 'package:famility/domain/tree_layout/tree_point.dart';

import 'generation_resolver_test.dart' as fixtures;

bool overlaps(TreeNode first, TreeNode second) {
  return first.left < second.right &&
      first.right > second.left &&
      first.top < second.bottom &&
      first.bottom > second.top;
}

void main() {
  const positioner = NodePositioner();
  const options = TreeLayoutOptions();

  group('NodePositioner', () {
    test('returns an empty positioning result', () {
      final result = positioner.position(fixtures.graph());

      expect(result.isEmpty, isTrue);
      expect(result.width, 0);
      expect(result.height, 0);
    });

    test('positions an isolated person at padding', () {
      final result = positioner.position(
        fixtures.graph(people: [fixtures.person('p1')]),
      );

      final node = result.nodeById('p1')!;

      expect(node.generation, 0);

      expect(node.position, const TreePoint(40, 40));

      expect(result.width, 260);
      expect(result.height, 170);
    });

    test('uses configured node dimensions', () {
      final result = positioner.position(
        fixtures.graph(people: [fixtures.person('p1')]),
        options: const TreeLayoutOptions(nodeWidth: 200, nodeHeight: 100),
      );

      final node = result.nodeById('p1')!;

      expect(node.width, 200);
      expect(node.height, 100);
    });

    test('positions children below parents', () {
      final result = positioner.position(
        fixtures.graph(
          people: [fixtures.person('p1'), fixtures.person('p2')],
          parents: [fixtures.parent('p1', 'p2')],
        ),
      );

      final parent = result.nodeById('p1')!;
      final child = result.nodeById('p2')!;

      expect(child.top - parent.bottom, options.verticalSpacing);
    });

    test('positions siblings on the same row', () {
      final result = positioner.position(
        fixtures.graph(
          people: [
            fixtures.person('p1'),
            fixtures.person('p2'),
            fixtures.person('p3'),
          ],
          parents: [fixtures.parent('p1', 'p2'), fixtures.parent('p1', 'p3')],
        ),
      );

      final first = result.nodeById('p2')!;
      final second = result.nodeById('p3')!;

      expect(first.top, second.top);
      expect(overlaps(first, second), isFalse);

      expect(second.left - first.right, options.horizontalSpacing);
    });

    test('uses partner spacing', () {
      final result = positioner.position(
        fixtures.graph(
          people: [fixtures.person('p1'), fixtures.person('p2')],
          partners: [fixtures.partner('p1', 'p2')],
        ),
      );

      final first = result.nodeById('p1')!;
      final second = result.nodeById('p2')!;

      expect(first.top, second.top);

      expect(second.left - first.right, options.partnerSpacing);
    });

    test('centers a child below a two-parent row', () {
      final result = positioner.position(
        fixtures.graph(
          people: [
            fixtures.person('p1'),
            fixtures.person('p2'),
            fixtures.person('p3'),
          ],
          parents: [fixtures.parent('p1', 'p3'), fixtures.parent('p2', 'p3')],
          partners: [fixtures.partner('p1', 'p2')],
        ),
      );

      final first = result.nodeById('p1')!;
      final second = result.nodeById('p2')!;
      final child = result.nodeById('p3')!;

      expect(child.center.x, (first.center.x + second.center.x) / 2);
    });

    test('separates disconnected components', () {
      final result = positioner.position(
        fixtures.graph(people: [fixtures.person('p1'), fixtures.person('p2')]),
      );

      final first = result.nodeById('p1')!;
      final second = result.nodeById('p2')!;

      expect(second.left - first.right, options.componentSpacing);
    });

    test('does not overlap nodes in a large family', () {
      final people = List.generate(30, (index) => fixtures.person('p$index'));

      final result = positioner.position(
        fixtures.graph(
          people: people,
          parents: [
            for (var i = 1; i < 30; i++)
              fixtures.parent('p${(i - 1) ~/ 2}', 'p$i'),
          ],
        ),
      );

      expect(result.nodeCount, 30);

      for (var i = 0; i < result.nodes.length; i++) {
        for (var j = i + 1; j < result.nodes.length; j++) {
          expect(
            overlaps(result.nodes[i], result.nodes[j]),
            isFalse,
            reason:
                '${result.nodes[i].id} overlaps '
                '${result.nodes[j].id}',
          );
        }
      }
    });

    test('keeps all nodes within canvas bounds', () {
      final result = positioner.position(
        fixtures.graph(
          people: [
            fixtures.person('p1'),
            fixtures.person('p2'),
            fixtures.person('p3'),
            fixtures.person('p4'),
          ],
          parents: [fixtures.parent('p1', 'p2'), fixtures.parent('p2', 'p3')],
        ),
      );

      for (final node in result.nodes) {
        expect(node.left, greaterThanOrEqualTo(options.padding));

        expect(node.top, greaterThanOrEqualTo(options.padding));

        expect(node.right, lessThanOrEqualTo(result.width - options.padding));

        expect(node.bottom, lessThanOrEqualTo(result.height - options.padding));
      }
    });

    test('excludes deleted people', () {
      final result = positioner.position(
        fixtures.graph(
          people: [
            fixtures.person('p1'),
            fixtures.person('p2', deletedAt: fixtures.now),
          ],
        ),
      );

      expect(result.nodeCount, 1);
      expect(result.containsPerson('p2'), isFalse);
    });

    test('preserves unresolved ancestry information', () {
      final result = positioner.position(
        fixtures.graph(
          people: [fixtures.person('p1'), fixtures.person('p2')],
          parents: [fixtures.parent('p1', 'p2'), fixtures.parent('p2', 'p1')],
        ),
      );

      expect(result.nodeCount, 2);
      expect(result.hasUnresolvedPeople, isTrue);

      expect(result.unresolvedPersonIds, unorderedEquals(['p1', 'p2']));
    });

    test('produces deterministic node positions', () {
      final people = [
        fixtures.person('p1'),
        fixtures.person('p2'),
        fixtures.person('p3'),
      ];

      final parents = [
        fixtures.parent('p1', 'p2'),
        fixtures.parent('p1', 'p3'),
      ];

      final first = positioner.position(
        fixtures.graph(people: people, parents: parents),
      );

      final second = positioner.position(
        fixtures.graph(
          people: people.reversed.toList(),
          parents: parents.reversed.toList(),
        ),
      );

      for (final node in first.nodes) {
        expect(second.nodeById(node.id)!.position, node.position);
      }

      expect(first.width, second.width);
      expect(first.height, second.height);
    });

    test('supports custom spacing and padding', () {
      const custom = TreeLayoutOptions(
        nodeWidth: 100,
        nodeHeight: 60,
        partnerSpacing: 20,
        padding: 10,
      );

      final result = positioner.position(
        fixtures.graph(
          people: [fixtures.person('p1'), fixtures.person('p2')],
          partners: [fixtures.partner('p1', 'p2')],
        ),
        options: custom,
      );

      expect(result.width, 240);
      expect(result.height, 80);
    });

    test('returns immutable node collections', () {
      final result = positioner.position(
        fixtures.graph(people: [fixtures.person('p1')]),
      );

      expect(() => result.nodes.clear(), throwsUnsupportedError);

      expect(
        () => result.unresolvedPersonIds.add('p1'),
        throwsUnsupportedError,
      );
    });
  });
}
