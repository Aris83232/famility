import '../entities/history_entry.dart';

abstract class HistoryRepository {
  Future<void> save(HistoryEntry entry);

  Future<HistoryEntry?> getById(String id);

  Future<List<HistoryEntry>> getForFamily(
    String familyId, {
    int limit = 100,
    int offset = 0,
  });

  Future<List<HistoryEntry>> getForPerson(
    String personId, {
    int limit = 100,
    int offset = 0,
  });

  Future<void> delete(String id);

  Future<void> clearForFamily(String familyId);
}
