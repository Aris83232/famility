import 'package:flutter_test/flutter_test.dart';

import 'package:famility/data/database/app_database.dart' hide HistoryEntry;
import 'package:famility/data/repositories/drift_history_repository.dart';
import 'package:famility/domain/entities/history_entry.dart';
import 'package:famility/domain/enums/history_action.dart';
import 'package:famility/domain/enums/history_entity_type.dart';

import '../database/test_database.dart';

void main() {
  late AppDatabase database;
  late DriftHistoryRepository repository;

  setUp(() {
    database = createTestDatabase();
    repository = DriftHistoryRepository(database);
  });

  tearDown(() async {
    await database.close();
  });

  HistoryEntry createEntry({
    required String id,
    String familyId = 'family-1',
    String? personId,
    String? relatedPersonId,
    DateTime? createdAt,
  }) {
    return HistoryEntry(
      id: id,
      familyId: familyId,
      action: HistoryAction.created,
      entityType: HistoryEntityType.person,
      entityId: 'entity-$id',
      title: 'Person created',
      description: 'Test history entry',
      personId: personId,
      relatedPersonId: relatedPersonId,
      createdAt: createdAt ?? DateTime(2026, 1, 1),
    );
  }

  test('saves and retrieves a history entry', () async {
    final entry = createEntry(id: 'history-1', personId: 'person-1');

    await repository.save(entry);

    expect(await repository.getById(entry.id), entry);
  });

  test('retrieves family history newest first', () async {
    await repository.save(
      createEntry(id: 'history-1', createdAt: DateTime(2026, 1, 1)),
    );
    await repository.save(
      createEntry(id: 'history-2', createdAt: DateTime(2026, 2, 1)),
    );

    final results = await repository.getForFamily('family-1');

    expect(results.map((entry) => entry.id).toList(), [
      'history-2',
      'history-1',
    ]);
  });

  test('supports family history pagination', () async {
    for (var i = 1; i <= 5; i++) {
      await repository.save(
        createEntry(id: 'history-$i', createdAt: DateTime(2026, 1, i)),
      );
    }

    final results = await repository.getForFamily(
      'family-1',
      limit: 2,
      offset: 1,
    );

    expect(results.length, 2);
    expect(results.map((entry) => entry.id).toList(), [
      'history-4',
      'history-3',
    ]);
  });

  test('retrieves history involving either person', () async {
    await repository.save(createEntry(id: 'history-1', personId: 'person-1'));
    await repository.save(
      createEntry(
        id: 'history-2',
        personId: 'person-2',
        relatedPersonId: 'person-1',
      ),
    );
    await repository.save(createEntry(id: 'history-3', personId: 'person-3'));

    final results = await repository.getForPerson('person-1');

    expect(results.length, 2);
    expect(results.map((entry) => entry.id).toSet(), {
      'history-1',
      'history-2',
    });
  });

  test('deletes an individual history entry', () async {
    await repository.save(createEntry(id: 'history-1'));

    await repository.delete('history-1');

    expect(await repository.getById('history-1'), isNull);
  });

  test('clears history for one family only', () async {
    await repository.save(createEntry(id: 'history-1', familyId: 'family-1'));
    await repository.save(createEntry(id: 'history-2', familyId: 'family-2'));

    await repository.clearForFamily('family-1');

    expect(await repository.getForFamily('family-1'), isEmpty);
    expect((await repository.getForFamily('family-2')).length, 1);
  });
}
