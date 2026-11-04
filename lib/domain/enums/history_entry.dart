import '../enums/history_action.dart';
import '../enums/history_entity_type.dart';

class HistoryEntry {
  final String id;
  final String familyId;

  final HistoryAction action;
  final HistoryEntityType entityType;

  final String entityId;
  final String title;
  final String? description;

  final String? personId;
  final String? relatedPersonId;

  final DateTime createdAt;

  const HistoryEntry({
    required this.id,
    required this.familyId,
    required this.action,
    required this.entityType,
    required this.entityId,
    required this.title,
    this.description,
    this.personId,
    this.relatedPersonId,
    required this.createdAt,
  });

  @override
  bool operator ==(Object other) {
    return other is HistoryEntry && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
