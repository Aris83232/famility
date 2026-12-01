import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:famility/application/providers/database_provider.dart';
import 'package:famility/application/providers/family_graph_providers.dart';
import 'package:famility/application/providers/repository_providers.dart';
import 'package:famility/application/services/family_graph_service.dart';
import 'package:famility/data/database/app_database.dart';

void main() {
  late AppDatabase database;
  late ProviderContainer container;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());

    container = ProviderContainer(
      overrides: [databaseProvider.overrideWithValue(database)],
    );
  });

  tearDown(() async {
    container.dispose();
    await database.close();
  });

  group('FamilyGraph providers', () {
    test('creates a FamilyGraphService', () {
      final service = container.read(familyGraphServiceProvider);

      expect(service, isA<FamilyGraphService>());
    });

    test('injects the existing repository providers', () {
      final service = container.read(familyGraphServiceProvider);

      expect(
        service.personRepository,
        same(container.read(personRepositoryProvider)),
      );

      expect(
        service.parentRepository,
        same(container.read(parentRelationshipRepositoryProvider)),
      );

      expect(
        service.partnerRepository,
        same(container.read(partnerRelationshipRepositoryProvider)),
      );
    });

    test('loads an empty family graph from the database', () async {
      final provider = familyGraphProvider('family-1');

      final subscription = container.listen(provider, (previous, next) {});

      addTearDown(subscription.close);

      final graph = await container.read(provider.future);

      expect(graph.familyId, 'family-1');
      expect(graph.activePeople, isEmpty);
      expect(graph.parentRelationships, isEmpty);
      expect(graph.partnerRelationships, isEmpty);
    });

    test('maintains separate graph state for each family', () async {
      final firstProvider = familyGraphProvider('family-1');
      final secondProvider = familyGraphProvider('family-2');

      final firstSubscription = container.listen(
        firstProvider,
        (previous, next) {},
      );

      final secondSubscription = container.listen(
        secondProvider,
        (previous, next) {},
      );

      addTearDown(firstSubscription.close);
      addTearDown(secondSubscription.close);

      final firstGraph = await container.read(firstProvider.future);

      final secondGraph = await container.read(secondProvider.future);

      expect(firstGraph.familyId, 'family-1');
      expect(secondGraph.familyId, 'family-2');
      expect(firstGraph, isNot(same(secondGraph)));
    });
  });
}
