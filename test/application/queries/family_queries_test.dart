import 'package:flutter_test/flutter_test.dart';

import 'package:famility/application/queries/get_family.dart';
import 'package:famility/application/queries/get_families.dart';

import 'package:famility/application/services/family_service.dart';
import 'package:famility/domain/entities/family.dart';
import 'package:famility/domain/repositories/family_repository.dart';

class FakeFamilyRepository implements FamilyRepository {
  final Map<String, Family> families = {};

  @override
  Future<Family?> getById(
    String familyId, {
    bool includeDeleted = false,
  }) async {
    return families[familyId];
  }

  @override
  Future<List<Family>> getAll({bool includeDeleted = false}) async {
    return families.values.toList();
  }

  @override
  Future<void> save(Family family) async {
    families[family.id] = family;
  }

  @override
  Future<void> softDelete(String familyId) async {}

  @override
  Future<void> restore(String familyId) async {}
}

Family createFamily({String id = 'family-001'}) {
  final now = DateTime.utc(2026, 1, 1);

  return Family(id: id, name: 'Smith Family', createdAt: now, updatedAt: now);
}

void main() {
  test('GetFamily returns a family', () async {
    final repo = FakeFamilyRepository();
    final family = createFamily();

    repo.families[family.id] = family;

    final query = GetFamily(FamilyService(repo));

    expect(await query.execute(family.id), family);
  });

  test('GetFamily returns null for missing family', () async {
    final repo = FakeFamilyRepository();

    final query = GetFamily(FamilyService(repo));

    expect(await query.execute('missing'), isNull);
  });

  test('GetFamilies returns all families', () async {
    final repo = FakeFamilyRepository();

    repo.families['family-001'] = createFamily(id: 'family-001');
    repo.families['family-002'] = createFamily(id: 'family-002');

    final query = GetFamilies(FamilyService(repo));

    final families = await query.execute();

    expect(families.length, 2);
  });

  test('GetFamilies returns empty list when repository is empty', () async {
    final repo = FakeFamilyRepository();

    final query = GetFamilies(FamilyService(repo));

    expect(await query.execute(), isEmpty);
  });
}
