import '../../domain/entities/family.dart';
import '../../domain/enums/history_action.dart';
import '../../domain/enums/history_entity_type.dart';
import '../../domain/repositories/family_repository.dart';
import 'activity_history_service.dart';

class FamilyService {
  final FamilyRepository repository;
  final ActivityHistoryService? history;

  FamilyService(this.repository, {this.history});

  Future<Family?> getFamily(String familyId, {bool includeDeleted = false}) {
    return repository.getById(familyId, includeDeleted: includeDeleted);
  }

  Future<List<Family>> getFamilies({bool includeDeleted = false}) {
    return repository.getAll(includeDeleted: includeDeleted);
  }

  Future<void> saveFamily(Family family) async {
    final existing = await repository.getById(family.id, includeDeleted: true);

    await repository.save(family);

    await history?.record(
      id: 'history_${DateTime.now().microsecondsSinceEpoch}',
      familyId: family.id,
      action: existing == null ? HistoryAction.created : HistoryAction.updated,
      entityType: HistoryEntityType.family,
      entityId: family.id,
      title: existing == null ? 'Family created' : 'Family updated',
      description: family.name,
    );
  }

  Future<void> deleteFamily(String familyId) async {
    final family = await repository.getById(familyId, includeDeleted: true);

    await repository.softDelete(familyId);

    if (family != null && !family.isDeleted) {
      await history?.record(
        id: 'history_${DateTime.now().microsecondsSinceEpoch}',
        familyId: familyId,
        action: HistoryAction.deleted,
        entityType: HistoryEntityType.family,
        entityId: familyId,
        title: 'Family deleted',
        description: family.name,
      );
    }
  }

  Future<void> restoreFamily(String familyId) async {
    final family = await repository.getById(familyId, includeDeleted: true);

    await repository.restore(familyId);

    if (family != null && family.isDeleted) {
      await history?.record(
        id: 'history_${DateTime.now().microsecondsSinceEpoch}',
        familyId: familyId,
        action: HistoryAction.restored,
        entityType: HistoryEntityType.family,
        entityId: familyId,
        title: 'Family restored',
        description: family.name,
      );
    }
  }
}
