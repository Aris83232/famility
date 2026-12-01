import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:famility/application/providers/family_graph_providers.dart';
import 'package:famility/application/providers/tree_layout_providers.dart';
import 'package:famility/domain/entities/family_graph.dart';
import 'package:famility/domain/entities/person.dart';
import 'package:famility/domain/tree_layout/tree_layout.dart';
import 'package:famility/domain/tree_layout/tree_layout_engine.dart';
import 'package:famility/domain/tree_layout/tree_layout_options.dart';

import '../../domain/tree_layout/generation_resolver_test.dart' as fixtures;

FamilyGraph createGraph(String familyId, {List<Person> people = const []}) {
  return FamilyGraph(
    familyId: familyId,
    people: people,
    parentRelationships: const [],
    partnerRelationships: const [],
  );
}

void main() {
  group('Tree layout providers', () {
    test('provides the layout engine', () {
      final container = ProviderContainer();

      addTearDown(container.dispose);

      expect(container.read(treeLayoutEngineProvider), isA<TreeLayoutEngine>());
    });

    test('provides default layout options', () {
      final container = ProviderContainer();

      addTearDown(container.dispose);

      final options = container.read(treeLayoutOptionsProvider);

      expect(options.nodeWidth, 180);
      expect(options.nodeHeight, 90);
      expect(options.horizontalSpacing, 40);
      expect(options.verticalSpacing, 100);
      expect(options.partnerSpacing, 30);
      expect(options.componentSpacing, 100);
      expect(options.padding, 40);
    });

    test('generates an empty family layout', () async {
      final container = ProviderContainer(
        overrides: [
          familyGraphProvider.overrideWith((ref, familyId) async {
            return createGraph(familyId);
          }),
        ],
      );

      addTearDown(container.dispose);

      final provider = treeLayoutProvider('family-1');

      final subscription = container.listen(provider, (_, _) {});

      addTearDown(subscription.close);

      final layout = await container.read(provider.future);

      expect(layout, isA<TreeLayout>());
      expect(layout.familyId, 'family-1');
      expect(layout.isEmpty, isTrue);
      expect(layout.nodeCount, 0);
      expect(layout.edgeCount, 0);
    });

    test('generates a populated family layout', () async {
      final graph = fixtures.graph(
        people: [
          fixtures.person('p1'),
          fixtures.person('p2'),
          fixtures.person('p3'),
        ],
        parents: [fixtures.parent('p1', 'p3'), fixtures.parent('p2', 'p3')],
        partners: [fixtures.partner('p1', 'p2')],
      );

      final container = ProviderContainer(
        overrides: [
          familyGraphProvider('family-1').overrideWith((ref) async => graph),
        ],
      );

      addTearDown(container.dispose);

      final provider = treeLayoutProvider('family-1');

      final subscription = container.listen(provider, (_, _) {});

      addTearDown(subscription.close);

      final layout = await container.read(provider.future);

      expect(layout.nodeCount, 3);
      expect(layout.edgeCount, 3);
      expect(layout.generationCount, 2);
      expect(layout.parentChildEdges, hasLength(2));
      expect(layout.partnerEdges, hasLength(1));
    });

    test('keeps different families isolated', () async {
      final container = ProviderContainer(
        overrides: [
          familyGraphProvider.overrideWith((ref, familyId) async {
            return createGraph(
              familyId,
              people: [
                Person(
                  id: '$familyId-person',
                  familyId: familyId,
                  createdAt: fixtures.now,
                  updatedAt: fixtures.now,
                ),
              ],
            );
          }),
        ],
      );

      addTearDown(container.dispose);

      final firstProvider = treeLayoutProvider('family-1');

      final secondProvider = treeLayoutProvider('family-2');

      final firstSubscription = container.listen(firstProvider, (_, _) {});

      final secondSubscription = container.listen(secondProvider, (_, _) {});

      addTearDown(firstSubscription.close);
      addTearDown(secondSubscription.close);

      final first = await container.read(firstProvider.future);

      final second = await container.read(secondProvider.future);

      expect(first.familyId, 'family-1');
      expect(second.familyId, 'family-2');

      expect(first.containsPerson('family-1-person'), isTrue);

      expect(first.containsPerson('family-2-person'), isFalse);

      expect(second.containsPerson('family-2-person'), isTrue);

      expect(second.containsPerson('family-1-person'), isFalse);
    });

    test('supports custom layout options', () async {
      final container = ProviderContainer(
        overrides: [
          treeLayoutOptionsProvider.overrideWithValue(
            const TreeLayoutOptions(
              nodeWidth: 220,
              nodeHeight: 110,
              padding: 50,
            ),
          ),
          familyGraphProvider('family-1').overrideWith((ref) async {
            return fixtures.graph(people: [fixtures.person('p1')]);
          }),
        ],
      );

      addTearDown(container.dispose);

      final provider = treeLayoutProvider('family-1');

      final subscription = container.listen(provider, (_, _) {});

      addTearDown(subscription.close);

      final layout = await container.read(provider.future);

      expect(layout.nodes.single.width, 220);
      expect(layout.nodes.single.height, 110);
      expect(layout.width, 320);
      expect(layout.height, 210);
    });

    test('recalculates layout after graph invalidation', () async {
      var peopleCount = 1;
      var fetchCount = 0;

      final container = ProviderContainer(
        overrides: [
          familyGraphProvider('family-1').overrideWith((ref) async {
            fetchCount++;

            return fixtures.graph(
              people: List.generate(
                peopleCount,
                (index) => fixtures.person('p$index'),
              ),
            );
          }),
        ],
      );

      addTearDown(container.dispose);

      final provider = treeLayoutProvider('family-1');

      final subscription = container.listen(provider, (_, _) {});

      addTearDown(subscription.close);

      final first = await container.read(provider.future);

      expect(first.nodeCount, 1);
      expect(fetchCount, 1);

      peopleCount = 3;

      container.invalidate(familyGraphProvider('family-1'));

      final second = await container.read(provider.future);

      expect(second.nodeCount, 3);
      expect(fetchCount, 2);
    });

    test('propagates family graph loading errors', () async {
      final container = ProviderContainer(
        retry: (_, _) => null,
        overrides: [
          familyGraphProvider('family-1').overrideWith((ref) async {
            throw StateError('Unable to load graph');
          }),
        ],
      );

      addTearDown(container.dispose);

      final provider = treeLayoutProvider('family-1');

      final subscription = container.listen(provider, (_, _) {});

      addTearDown(subscription.close);

      await expectLater(container.read(provider.future), throwsA(anything));

      expect(container.read(provider).hasError, isTrue);
    });
  });
}
