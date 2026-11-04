import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:famility/application/providers/service_providers.dart';
import 'package:famility/application/services/activity_history_service.dart';
import 'package:famility/domain/entities/history_entry.dart';
import 'package:famility/domain/enums/history_action.dart';
import 'package:famility/domain/enums/history_entity_type.dart';
import 'package:famility/domain/repositories/history_repository.dart';
import 'package:famility/presentation/screens/activity_history_screen.dart';

class FakeHistoryRepository implements HistoryRepository {
  final List<HistoryEntry> entries;

  int familyFetchCount = 0;
  int personFetchCount = 0;
  int clearCount = 0;

  String? lastFamilyId;
  String? lastPersonId;

  FakeHistoryRepository({List<HistoryEntry>? entries})
    : entries = List.of(entries ?? []);

  @override
  Future<void> save(HistoryEntry entry) async {
    entries.removeWhere((item) => item.id == entry.id);
    entries.add(entry);
  }

  @override
  Future<HistoryEntry?> getById(String id) async {
    for (final entry in entries) {
      if (entry.id == id) return entry;
    }
    return null;
  }

  @override
  Future<List<HistoryEntry>> getForFamily(
    String familyId, {
    int limit = 100,
    int offset = 0,
  }) async {
    familyFetchCount++;
    lastFamilyId = familyId;

    final filtered =
        entries.where((entry) => entry.familyId == familyId).toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return filtered.skip(offset).take(limit).toList();
  }

  @override
  Future<List<HistoryEntry>> getForPerson(
    String personId, {
    int limit = 100,
    int offset = 0,
  }) async {
    personFetchCount++;
    lastPersonId = personId;

    final filtered =
        entries
            .where(
              (entry) =>
                  entry.personId == personId ||
                  entry.relatedPersonId == personId,
            )
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return filtered.skip(offset).take(limit).toList();
  }

  @override
  Future<void> delete(String id) async {
    entries.removeWhere((entry) => entry.id == id);
  }

  @override
  Future<void> clearForFamily(String familyId) async {
    clearCount++;
    entries.removeWhere((entry) => entry.familyId == familyId);
  }
}

HistoryEntry createEntry({
  required String id,
  String familyId = 'family-1',
  String? personId = 'person-1',
  String? relatedPersonId,
  String? title,
  DateTime? createdAt,
}) {
  return HistoryEntry(
    id: id,
    familyId: familyId,
    action: HistoryAction.created,
    entityType: HistoryEntityType.person,
    entityId: id,
    title: title ?? 'History item $id',
    description: 'Test description',
    personId: personId,
    relatedPersonId: relatedPersonId,
    createdAt: createdAt ?? DateTime.utc(2026, 1, 1),
  );
}

Widget createTestApp(
  FakeHistoryRepository repository, {
  String? familyId = 'family-1',
  String? personId,
  String? personName,
}) {
  return ProviderScope(
    overrides: [
      activityHistoryServiceProvider.overrideWithValue(
        ActivityHistoryService(repository),
      ),
    ],
    child: MaterialApp(
      home: ActivityHistoryScreen(
        familyId: personId == null ? familyId : null,
        personId: personId,
        personName: personName,
      ),
    ),
  );
}

void main() {
  group('ActivityHistoryScreen', () {
    testWidgets('loads family activity history', (tester) async {
      final repository = FakeHistoryRepository(
        entries: [createEntry(id: '1', title: 'Person added')],
      );

      await tester.pumpWidget(createTestApp(repository));
      await tester.pumpAndSettle();

      expect(find.text('Activity History'), findsOneWidget);
      expect(find.text('Person added'), findsOneWidget);
      expect(repository.familyFetchCount, 1);
      expect(repository.lastFamilyId, 'family-1');
    });

    testWidgets('loads person-specific activity history', (tester) async {
      final repository = FakeHistoryRepository(
        entries: [
          createEntry(id: '1', title: 'Alice added', personId: 'person-1'),
          createEntry(id: '2', title: 'Bob added', personId: 'person-2'),
        ],
      );

      await tester.pumpWidget(
        createTestApp(repository, personId: 'person-1', personName: 'Alice'),
      );
      await tester.pumpAndSettle();

      expect(find.text('Alice History'), findsOneWidget);
      expect(find.text('Alice added'), findsOneWidget);
      expect(find.text('Bob added'), findsNothing);
      expect(repository.personFetchCount, 1);
      expect(repository.lastPersonId, 'person-1');
      expect(find.byTooltip('Clear History'), findsNothing);
    });

    testWidgets('shows empty state when no history exists', (tester) async {
      final repository = FakeHistoryRepository();

      await tester.pumpWidget(createTestApp(repository));
      await tester.pumpAndSettle();

      expect(find.text('No activity recorded yet.'), findsOneWidget);
      expect(find.text('Activity History'), findsOneWidget);
    });

    testWidgets('loads additional entries using pagination', (tester) async {
      final entries = List.generate(
        55,
        (index) => createEntry(
          id: '$index',
          title: 'History item $index',
          createdAt: DateTime.utc(2026, 1, 1).add(Duration(minutes: index)),
        ),
      );

      final repository = FakeHistoryRepository(entries: entries);

      await tester.pumpWidget(createTestApp(repository));
      await tester.pumpAndSettle();

      expect(find.text('50 entries loaded'), findsOneWidget);
      expect(repository.familyFetchCount, 1);

      await tester.scrollUntilVisible(
        find.text('Load More'),
        300,
        scrollable: find.byType(Scrollable).first,
      );

      await tester.tap(find.text('Load More'));
      await tester.pumpAndSettle();

      // Verify that the second page was requested.
      expect(repository.familyFetchCount, 2);

      // The oldest entry belongs to the second page.
      await tester.scrollUntilVisible(
        find.text('History item 0'),
        300,
        scrollable: find.byType(Scrollable).first,
      );

      expect(find.text('History item 0'), findsOneWidget);
    });

    testWidgets('refreshes history from the app bar', (tester) async {
      final repository = FakeHistoryRepository(entries: [createEntry(id: '1')]);

      await tester.pumpWidget(createTestApp(repository));
      await tester.pumpAndSettle();

      expect(repository.familyFetchCount, 1);

      await tester.tap(find.byTooltip('Refresh'));
      await tester.pumpAndSettle();

      expect(repository.familyFetchCount, 2);
    });

    testWidgets('pull-to-refresh reloads history', (tester) async {
      final repository = FakeHistoryRepository(entries: [createEntry(id: '1')]);

      await tester.pumpWidget(createTestApp(repository));
      await tester.pumpAndSettle();

      expect(repository.familyFetchCount, 1);

      await tester.drag(find.byType(ListView), const Offset(0, 450));
      await tester.pumpAndSettle();

      expect(repository.familyFetchCount, 2);
    });

    testWidgets('canceling clear history keeps existing entries', (
      tester,
    ) async {
      final repository = FakeHistoryRepository(
        entries: [createEntry(id: '1', title: 'Existing entry')],
      );

      await tester.pumpWidget(createTestApp(repository));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Clear History'));
      await tester.pumpAndSettle();

      expect(find.text('Clear Activity History?'), findsOneWidget);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(repository.clearCount, 0);
      expect(find.text('Existing entry'), findsOneWidget);
    });

    testWidgets('confirmation clears family history', (tester) async {
      final repository = FakeHistoryRepository(
        entries: [createEntry(id: '1', title: 'Existing entry')],
      );

      await tester.pumpWidget(createTestApp(repository));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Clear History'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Clear History'));
      await tester.pumpAndSettle();

      expect(repository.clearCount, 1);
      expect(repository.entries, isEmpty);
      expect(find.text('No activity recorded yet.'), findsOneWidget);
      expect(find.text('Activity history cleared.'), findsOneWidget);
    });
  });
}
