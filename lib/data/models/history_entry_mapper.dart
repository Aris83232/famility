import 'package:drift/drift.dart';

import '../database/app_database.dart' as db;
import '../../domain/entities/history_entry.dart' as domain;
import '../../domain/enums/history_action.dart';
import '../../domain/enums/history_entity_type.dart';

extension HistoryEntryDataMapper on db.HistoryEntry {
  domain.HistoryEntry toDomain() {
    return domain.HistoryEntry(
      id: id,
      familyId: familyId,
      action: HistoryAction.values.firstWhere((value) => value.name == action),
      entityType: HistoryEntityType.values.firstWhere(
        (value) => value.name == entityType,
      ),
      entityId: entityId,
      title: title,
      description: description,
      personId: personId,
      relatedPersonId: relatedPersonId,
      createdAt: createdAt,
    );
  }
}

extension HistoryEntryDomainMapper on domain.HistoryEntry {
  db.HistoryEntriesCompanion toCompanion() {
    return db.HistoryEntriesCompanion(
      id: Value(id),
      familyId: Value(familyId),
      action: Value(action.name),
      entityType: Value(entityType.name),
      entityId: Value(entityId),
      title: Value(title),
      description: Value(description),
      personId: Value(personId),
      relatedPersonId: Value(relatedPersonId),
      createdAt: Value(createdAt),
    );
  }
}
