import 'package:flutter_test/flutter_test.dart';

import 'package:famility/domain/tree_layout/connected_component_resolver.dart';

import 'generation_resolver_test.dart' as fixtures;

void main() {
  const resolver = ConnectedComponentResolver();

  group('ConnectedComponentResolver', () {
    test('returns no components for an empty graph', () {
      final result = resolver.resolve(fixtures.graph());

      expect(result, isEmpty);
    });

    test('creates a component for an isolated person', () {
      final result = resolver.resolve(
        fixtures.graph(people: [fixtures.person('p1')]),
      );

      expect(result, [
        ['p1'],
      ]);
    });

    test('connects parents and children', () {
      final result = resolver.resolve(
        fixtures.graph(
          people: [
            fixtures.person('p1'),
            fixtures.person('p2'),
            fixtures.person('p3'),
          ],
          parents: [fixtures.parent('p1', 'p2'), fixtures.parent('p2', 'p3')],
        ),
      );

      expect(result, [
        ['p1', 'p2', 'p3'],
      ]);
    });

    test('connects partners', () {
      final result = resolver.resolve(
        fixtures.graph(
          people: [fixtures.person('p1'), fixtures.person('p2')],
          partners: [fixtures.partner('p1', 'p2')],
        ),
      );

      expect(result, [
        ['p1', 'p2'],
      ]);
    });

    test('separates disconnected branches', () {
      final result = resolver.resolve(
        fixtures.graph(
          people: [
            fixtures.person('p1'),
            fixtures.person('p2'),
            fixtures.person('p3'),
            fixtures.person('p4'),
            fixtures.person('p5'),
          ],
          parents: [fixtures.parent('p1', 'p2'), fixtures.parent('p3', 'p4')],
        ),
      );

      expect(result, [
        ['p1', 'p2'],
        ['p3', 'p4'],
        ['p5'],
      ]);
    });

    test('connects branches through a partnership', () {
      final result = resolver.resolve(
        fixtures.graph(
          people: [
            fixtures.person('p1'),
            fixtures.person('p2'),
            fixtures.person('p3'),
            fixtures.person('p4'),
          ],
          parents: [fixtures.parent('p1', 'p2'), fixtures.parent('p3', 'p4')],
          partners: [fixtures.partner('p2', 'p4')],
        ),
      );

      expect(result, [
        ['p1', 'p2', 'p3', 'p4'],
      ]);
    });

    test('ignores deleted people', () {
      final result = resolver.resolve(
        fixtures.graph(
          people: [
            fixtures.person('p1'),
            fixtures.person('p2', deletedAt: fixtures.now),
          ],
          parents: [fixtures.parent('p1', 'p2')],
        ),
      );

      expect(result, [
        ['p1'],
      ]);
    });

    test('handles circular relationships', () {
      final result = resolver.resolve(
        fixtures.graph(
          people: [fixtures.person('p1'), fixtures.person('p2')],
          parents: [fixtures.parent('p1', 'p2'), fixtures.parent('p2', 'p1')],
        ),
      );

      expect(result, [
        ['p1', 'p2'],
      ]);
    });

    test('returns deterministic components', () {
      final result = resolver.resolve(
        fixtures.graph(
          people: [
            fixtures.person('p3'),
            fixtures.person('p2'),
            fixtures.person('p1'),
          ],
          parents: [fixtures.parent('p1', 'p3')],
        ),
      );

      expect(result, [
        ['p1', 'p3'],
        ['p2'],
      ]);
    });

    test('returns immutable components', () {
      final result = resolver.resolve(
        fixtures.graph(people: [fixtures.person('p1')]),
      );

      expect(() => result.add(['p2']), throwsUnsupportedError);

      expect(() => result.first.add('p2'), throwsUnsupportedError);
    });
  });
}
