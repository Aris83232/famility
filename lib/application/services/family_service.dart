import '../../domain/entities/family.dart';
import '../../domain/repositories/family_repository.dart';

class FamilyService {
  final FamilyRepository repository;

  FamilyService(this.repository);

  Future<Family?> getFamily(String familyId, {bool includeDeleted = false}) {
    return repository.getById(familyId, includeDeleted: includeDeleted);
  }

  Future<List<Family>> getFamilies({bool includeDeleted = false}) {
    return repository.getAll(includeDeleted: includeDeleted);
  }

  Future<void> saveFamily(Family family) {
    return repository.save(family);
  }

  Future<void> deleteFamily(String familyId) {
    return repository.softDelete(familyId);
  }

  Future<void> restoreFamily(String familyId) {
    return repository.restore(familyId);
  }
}
