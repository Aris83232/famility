import '../../domain/entities/history_entry.dart';
import '../../domain/enums/history_action.dart';
import '../../domain/enums/history_entity_type.dart';
import '../../domain/repositories/history_repository.dart';

class ActivityHistoryService {
  final HistoryRepository repository;

  const ActivityHistoryService(this.repository);

  Future<void> record({
    required String id,
    required String familyId,
    required HistoryAction action,
    required HistoryEntityType entityType,
    required String entityId,
    required String title,
    String? description,
    String? personId,
    String? relatedPersonId,
    DateTime? createdAt,
  }) {
    final entry = HistoryEntry(
      id: id,
      familyId: familyId,
      action: action,
      entityType: entityType,
      entityId: entityId,
      title: title,
      description: description,
      personId: personId,
      relatedPersonId: relatedPersonId,
      createdAt: createdAt ?? DateTime.now(),
    );

    return repository.save(entry);
  }

  Future<HistoryEntry?> getById(String id) => repository.getById(id);

  Future<List<HistoryEntry>> getForFamily(
    String familyId, {
    int limit = 100,
    int offset = 0,
  }) {
    return repository.getForFamily(familyId, limit: limit, offset: offset);
  }

  Future<List<HistoryEntry>> getForPerson(
    String personId, {
    int limit = 100,
    int offset = 0,
  }) {
    return repository.getForPerson(personId, limit: limit, offset: offset);
  }

  Future<void> delete(String id) => repository.delete(id);

  Future<void> clearForFamily(String familyId) =>
      repository.clearForFamily(familyId);
}
