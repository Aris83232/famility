import 'package:flutter_test/flutter_test.dart';

import 'package:famility/data/repositories/drift_family_repository.dart';
import 'package:famility/domain/entities/family.dart';

import '../database/test_database.dart';

void main() {
  late final database = createTestDatabase();
  late final repository = DriftFamilyRepository(database);

  tearDownAll(() async {
    await database.close();
  });

  test('saves and retrieves a family', () async {
    final now = DateTime(2026, 9, 10);

    final family = Family(
      id: 'family-1',
      name: 'Test Family',
      createdAt: now,
      updatedAt: now,
    );

    await repository.save(family);

    final result = await repository.getById('family-1');

    expect(result, family);
    expect(result?.name, 'Test Family');
  });

  test('returns only active families by default', () async {
    final now = DateTime(2026, 9, 10);

    final family = Family(
      id: 'family-2',
      name: 'Deleted Family',
      createdAt: now,
      updatedAt: now,
    );

    await repository.save(family);
    await repository.softDelete('family-2');

    final activeFamilies = await repository.getAll();

    expect(
      activeFamilies.any((item) => item.id == 'family-2'),
      isFalse,
    );

    final allFamilies = await repository.getAll(
      includeDeleted: true,
    );

    expect(
      allFamilies.any((item) => item.id == 'family-2'),
      isTrue,
    );
  });

  test('restores a soft-deleted family', () async {
    final now = DateTime(2026, 9, 10);

    final family = Family(
      id: 'family-3',
      name: 'Restorable Family',
      createdAt: now,
      updatedAt: now,
    );

    await repository.save(family);
    await repository.softDelete('family-3');

    expect(
      await repository.getById('family-3'),
      isNull,
    );

    expect(
      await repository.getById(
        'family-3',
        includeDeleted: true,
      ),
      isNotNull,
    );

    await repository.restore('family-3');

    final restored = await repository.getById('family-3');

    expect(restored, isNotNull);
    expect(restored!.deletedAt, isNull);
  });

  test('updates an existing family', () async {
    final now = DateTime(2026, 9, 10);

    final original = Family(
      id: 'family-4',
      name: 'Original Name',
      createdAt: now,
      updatedAt: now,
    );

    await repository.save(original);

    final updated = original.copyWith(
      name: 'Updated Name',
      updatedAt: now.add(const Duration(minutes: 5)),
    );

    await repository.save(updated);

    final result = await repository.getById('family-4');

    expect(result?.name, 'Updated Name');
    expect(result?.updatedAt, updated.updatedAt);
  });
}