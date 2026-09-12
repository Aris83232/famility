import 'package:flutter_test/flutter_test.dart';

import 'package:famility/application/services/family_service.dart';
import 'package:famility/domain/entities/family.dart';
import 'package:famility/domain/repositories/family_repository.dart';

class FakeFamilyRepository implements FamilyRepository {
  final Map<String, Family> families = {};

  int saveCalls = 0;
  int deleteCalls = 0;
  int restoreCalls = 0;

  @override
  Future<Family?> getById(
    String familyId, {
    bool includeDeleted = false,
  }) async {
    final family = families[familyId];

    if (family == null) {
      return null;
    }

    if (!includeDeleted && family.isDeleted) {
      return null;
    }

    return family;
  }

  @override
  Future<List<Family>> getAll({bool includeDeleted = false}) async {
    return families.values
        .where((family) => includeDeleted || !family.isDeleted)
        .toList();
  }

  @override
  Future<void> save(Family family) async {
    saveCalls++;
    families[family.id] = family;
  }

  @override
  Future<void> softDelete(String familyId) async {
    deleteCalls++;
  }

  @override
  Future<void> restore(String familyId) async {
    restoreCalls++;
  }
}

Family createFamily({String id = 'family-001', String? name = 'Test Family'}) {
  final now = DateTime.utc(2026, 1, 1);

  return Family(id: id, name: name, createdAt: now, updatedAt: now);
}

void main() {
  late FakeFamilyRepository repository;
  late FamilyService service;

  setUp(() {
    repository = FakeFamilyRepository();
    service = FamilyService(repository);
  });

  test('saveFamily saves a family', () async {
    final family = createFamily();

    await service.saveFamily(family);

    expect(repository.saveCalls, 1);
    expect(repository.families[family.id], family);
  });

  test('getFamily delegates to repository', () async {
    final family = createFamily();

    repository.families[family.id] = family;

    final result = await service.getFamily(family.id);

    expect(result, family);
  });

  test('getFamilies delegates to repository', () async {
    final family1 = createFamily(id: 'family-001', name: 'Family One');

    final family2 = createFamily(id: 'family-002', name: 'Family Two');

    repository.families[family1.id] = family1;
    repository.families[family2.id] = family2;

    final result = await service.getFamilies();

    expect(result, hasLength(2));
    expect(result, contains(family1));
    expect(result, contains(family2));
  });

  test('deleteFamily delegates to repository', () async {
    await service.deleteFamily('family-001');

    expect(repository.deleteCalls, 1);
  });

  test('restoreFamily delegates to repository', () async {
    await service.restoreFamily('family-001');

    expect(repository.restoreCalls, 1);
  });

  test('getFamily excludes deleted family by default', () async {
    final family = createFamily().copyWith(deletedAt: DateTime.utc(2026, 2, 1));

    repository.families[family.id] = family;

    final result = await service.getFamily(family.id);

    expect(result, isNull);
  });

  test('getFamily can include deleted family', () async {
    final family = createFamily().copyWith(deletedAt: DateTime.utc(2026, 2, 1));

    repository.families[family.id] = family;

    final result = await service.getFamily(family.id, includeDeleted: true);

    expect(result, family);
  });

  test('getFamilies excludes deleted families by default', () async {
    final activeFamily = createFamily(
      id: 'family-active',
      name: 'Active Family',
    );

    final deletedFamily = createFamily(
      id: 'family-deleted',
      name: 'Deleted Family',
    ).copyWith(deletedAt: DateTime.utc(2026, 2, 1));

    repository.families[activeFamily.id] = activeFamily;
    repository.families[deletedFamily.id] = deletedFamily;

    final result = await service.getFamilies();

    expect(result, hasLength(1));
    expect(result.single, activeFamily);
  });

  test('getFamilies can include deleted families', () async {
    final activeFamily = createFamily(
      id: 'family-active',
      name: 'Active Family',
    );

    final deletedFamily = createFamily(
      id: 'family-deleted',
      name: 'Deleted Family',
    ).copyWith(deletedAt: DateTime.utc(2026, 2, 1));

    repository.families[activeFamily.id] = activeFamily;
    repository.families[deletedFamily.id] = deletedFamily;

    final result = await service.getFamilies(includeDeleted: true);

    expect(result, hasLength(2));
    expect(result, contains(activeFamily));
    expect(result, contains(deletedFamily));
  });
}
