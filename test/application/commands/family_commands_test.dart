import 'package:flutter_test/flutter_test.dart';

import 'package:famility/application/commands/create_family.dart';
import 'package:famility/application/commands/update_family.dart';
import 'package:famility/application/commands/delete_family.dart';
import 'package:famility/application/commands/restore_family.dart';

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
    return families[familyId];
  }

  @override
  Future<List<Family>> getAll({bool includeDeleted = false}) async {
    return families.values.toList();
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

Family createFamily({String id = 'family-001'}) {
  final now = DateTime.utc(2026, 1, 1);

  return Family(id: id, name: 'Smith Family', createdAt: now, updatedAt: now);
}

void main() {
  late FakeFamilyRepository repository;
  late FamilyService service;

  setUp(() {
    repository = FakeFamilyRepository();
    service = FamilyService(repository);
  });

  test('CreateFamily saves a family', () async {
    final command = CreateFamily(service);
    final family = createFamily();

    await command.execute(family);

    expect(repository.saveCalls, 1);
    expect(repository.families[family.id], family);
  });

  test('UpdateFamily saves updated family', () async {
    final command = UpdateFamily(service);
    final family = createFamily();

    await command.execute(family);

    expect(repository.saveCalls, 1);
  });

  test('DeleteFamily delegates deletion', () async {
    final command = DeleteFamily(service);

    await command.execute('family-001');

    expect(repository.deleteCalls, 1);
  });

  test('RestoreFamily delegates restoration', () async {
    final command = RestoreFamily(service);

    await command.execute('family-001');

    expect(repository.restoreCalls, 1);
  });
}
