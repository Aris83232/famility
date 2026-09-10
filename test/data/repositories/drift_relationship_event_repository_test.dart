import 'package:flutter_test/flutter_test.dart';

import 'package:famility/data/database/app_database.dart' as db;
import 'package:famility/data/repositories/drift_relationship_event_repository.dart';
import 'package:famility/domain/entities/relationship_event.dart'
    as domain;
import 'package:famility/domain/enums/confidence.dart';
import 'package:famility/domain/enums/date_precision.dart';
import 'package:famility/domain/enums/date_qualifier.dart';
import 'package:famility/domain/enums/relationship_event_type.dart';
import 'package:famility/domain/value_objects/family_date.dart';

import '../database/test_database.dart';

void main() {
  late db.AppDatabase database;
  late DriftRelationshipEventRepository repository;

  setUp(() {
    database = createTestDatabase();
    repository = DriftRelationshipEventRepository(database);
  });

  tearDown(() async {
    await database.close();
  });

  test('saves and retrieves a relationship event', () async {
    final now = DateTime(2026, 9, 10);

    final event = domain.RelationshipEvent(
      id: 'event-1',
      relationshipId: 'partner-rel-1',
      type: RelationshipEventType.married,
      date: const FamilyDate.day(
        2020,
        5,
        15,
      ),
      confidence: Confidence.confirmed,
      notes: 'Wedding ceremony',
      createdAt: now,
      updatedAt: now,
    );

    await repository.save(event);

    final result = await repository.getById('event-1');

    expect(result, event);
    expect(result?.relationshipId, 'partner-rel-1');
    expect(
      result?.type,
      RelationshipEventType.married,
    );
    expect(
      result?.date,
      const FamilyDate.day(2020, 5, 15),
    );
    expect(result?.confidence, Confidence.confirmed);
    expect(result?.notes, 'Wedding ceremony');
  });

  test('retrieves all events for a relationship', () async {
    final now = DateTime(2026, 9, 10);

    final event1 = domain.RelationshipEvent(
      id: 'event-2',
      relationshipId: 'partner-rel-2',
      type: RelationshipEventType.engaged,
      date: const FamilyDate.year(2019),
      confidence: Confidence.confirmed,
      createdAt: now,
      updatedAt: now,
    );

    final event2 = domain.RelationshipEvent(
      id: 'event-3',
      relationshipId: 'partner-rel-2',
      type: RelationshipEventType.married,
      date: const FamilyDate.day(2020, 6, 20),
      confidence: Confidence.confirmed,
      createdAt: now,
      updatedAt: now,
    );

    final event3 = domain.RelationshipEvent(
      id: 'event-4',
      relationshipId: 'partner-rel-3',
      type: RelationshipEventType.married,
      date: const FamilyDate.year(2021),
      confidence: Confidence.probable,
      createdAt: now,
      updatedAt: now,
    );

    await repository.save(event1);
    await repository.save(event2);
    await repository.save(event3);

    final results = await repository.getForRelationship(
      'partner-rel-2',
    );

    expect(results.length, 2);

    expect(
      results.map((item) => item.id),
      containsAll(<String>[
        'event-2',
        'event-3',
      ]),
    );
  });

  test('supports events without a date', () async {
    final now = DateTime(2026, 9, 10);

    final event = domain.RelationshipEvent(
      id: 'event-5',
      relationshipId: 'partner-rel-4',
      type: RelationshipEventType.separated,
      confidence: Confidence.unknown,
      createdAt: now,
      updatedAt: now,
    );

    await repository.save(event);

    final result = await repository.getById('event-5');

    expect(result, isNotNull);
    expect(result!.date, isNull);
    expect(result.type, RelationshipEventType.separated);
    expect(result.confidence, Confidence.unknown);
  });

  test('preserves date precision and qualifier', () async {
    final now = DateTime(2026, 9, 10);

    final event = domain.RelationshipEvent(
      id: 'event-6',
      relationshipId: 'partner-rel-5',
      type: RelationshipEventType.divorced,
      date: const FamilyDate(
        year: 2022,
        month: 8,
        precision: DatePrecision.month,
        qualifier: DateQualifier.approximate,
      ),
      confidence: Confidence.probable,
      createdAt: now,
      updatedAt: now,
    );

    await repository.save(event);

    final result = await repository.getById('event-6');

    expect(result, isNotNull);
    expect(
      result!.date,
      const FamilyDate(
        year: 2022,
        month: 8,
        precision: DatePrecision.month,
        qualifier: DateQualifier.approximate,
      ),
    );
  });

  test('updates an existing relationship event', () async {
    final now = DateTime(2026, 9, 10);

    final original = domain.RelationshipEvent(
      id: 'event-7',
      relationshipId: 'partner-rel-6',
      type: RelationshipEventType.engaged,
      date: const FamilyDate.year(2019),
      confidence: Confidence.possible,
      notes: 'Initial information',
      createdAt: now,
      updatedAt: now,
    );

    await repository.save(original);

    final updated = domain.RelationshipEvent(
      id: original.id,
      relationshipId: original.relationshipId,
      type: RelationshipEventType.married,
      date: const FamilyDate.day(
        2020,
        4,
        12,
      ),
      confidence: Confidence.confirmed,
      notes: 'Confirmed wedding date',
      createdAt: original.createdAt,
      updatedAt: now.add(
        const Duration(minutes: 5),
      ),
    );

    await repository.save(updated);

    final result = await repository.getById('event-7');

    expect(result, isNotNull);
    expect(result!.type, RelationshipEventType.married);
    expect(
      result.date,
      const FamilyDate.day(2020, 4, 12),
    );
    expect(result.confidence, Confidence.confirmed);
    expect(result.notes, 'Confirmed wedding date');
    expect(result.updatedAt, updated.updatedAt);
  });

  test('deletes a relationship event', () async {
    final now = DateTime(2026, 9, 10);

    final event = domain.RelationshipEvent(
      id: 'event-8',
      relationshipId: 'partner-rel-7',
      type: RelationshipEventType.ended,
      confidence: Confidence.confirmed,
      createdAt: now,
      updatedAt: now,
    );

    await repository.save(event);

    expect(
      await repository.getById('event-8'),
      isNotNull,
    );

    await repository.delete('event-8');

    expect(
      await repository.getById('event-8'),
      isNull,
    );

    final results = await repository.getForRelationship(
      'partner-rel-7',
    );

    expect(results, isEmpty);
  });
}