import '../entities/family.dart';

abstract interface class FamilyRepository {
  Future<Family?> getById(
    String familyId, {
    bool includeDeleted = false,
  });

  Future<List<Family>> getAll({
    bool includeDeleted = false,
  });

  Future<void> save(Family family);

  Future<void> softDelete(String familyId);

  Future<void> restore(String familyId);
}