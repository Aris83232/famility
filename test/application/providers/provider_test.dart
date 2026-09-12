import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:famility/application/providers/database_provider.dart';
import 'package:famility/application/providers/repository_providers.dart';
import 'package:famility/application/providers/service_providers.dart';
import 'package:famility/application/services/family_service.dart';
import 'package:famility/application/services/person_service.dart';
import 'package:famility/data/database/app_database.dart';
import 'package:famility/domain/repositories/family_repository.dart';
import 'package:famility/domain/repositories/person_repository.dart';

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

  test('database provider returns the configured database', () {
    expect(container.read(databaseProvider), same(database));
  });

  test('family repository provider creates a FamilyRepository', () {
    final repository = container.read(familyRepositoryProvider);

    expect(repository, isA<FamilyRepository>());
  });

  test('person repository provider creates a PersonRepository', () {
    final repository = container.read(personRepositoryProvider);

    expect(repository, isA<PersonRepository>());
  });

  test('family service provider creates a FamilyService', () {
    final service = container.read(familyServiceProvider);

    expect(service, isA<FamilyService>());
  });

  test('person service provider creates a PersonService', () {
    final service = container.read(personServiceProvider);

    expect(service, isA<PersonService>());
  });
}
