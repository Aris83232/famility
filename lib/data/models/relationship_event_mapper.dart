import 'package:drift/drift.dart';

import '../../domain/entities/relationship_event.dart' as domain;
import '../../domain/enums/confidence.dart';
import '../../domain/enums/date_precision.dart';
import '../../domain/enums/date_qualifier.dart';
import '../../domain/enums/relationship_event_type.dart';
import '../../domain/value_objects/family_date.dart';
import '../database/app_database.dart' as db;

extension RelationshipEventDataMapper
    on db.RelationshipEvent {
  domain.RelationshipEvent toDomain() {
    return domain.RelationshipEvent(
      id: id,
      relationshipId: relationshipId,
      type: _typeFromString(type),
      date: _familyDateFromColumns(
        year: dateYear,
        month: dateMonth,
        day: dateDay,
        precision: datePrecision,
        qualifier: dateQualifier,
      ),
      confidence: _confidenceFromString(confidence),
      notes: notes,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

extension RelationshipEventDomainMapper
    on domain.RelationshipEvent {
  db.RelationshipEventsCompanion toCompanion() {
    return db.RelationshipEventsCompanion(
      id: Value(id),
      relationshipId: Value(relationshipId),
      type: Value(type.name),
      dateYear: Value(date?.year?.toString()),
      dateMonth: Value(date?.month?.toString()),
      dateDay: Value(date?.day?.toString()),
      datePrecision: Value(date?.precision.name),
      dateQualifier: Value(date?.qualifier.name),
      confidence: Value(confidence.name),
      notes: Value(notes),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }
}

RelationshipEventType _typeFromString(String value) {
  return RelationshipEventType.values.firstWhere(
    (item) => item.name == value,
    orElse: () => RelationshipEventType.ended,
  );
}

Confidence _confidenceFromString(String value) {
  return Confidence.values.firstWhere(
    (item) => item.name == value,
    orElse: () => Confidence.unknown,
  );
}

FamilyDate? _familyDateFromColumns({
  required String? year,
  required String? month,
  required String? day,
  required String? precision,
  required String? qualifier,
}) {
  if (year == null && month == null && day == null) {
    return null;
  }

  final parsedYear = int.tryParse(year ?? '');
  final parsedMonth = int.tryParse(month ?? '');
  final parsedDay = int.tryParse(day ?? '');

  final parsedPrecision = DatePrecision.values.firstWhere(
    (item) => item.name == precision,
    orElse: () => DatePrecision.year,
  );

  final parsedQualifier = DateQualifier.values.firstWhere(
    (item) => item.name == qualifier,
    orElse: () => DateQualifier.exact,
  );

  return FamilyDate(
    year: parsedYear,
    month: parsedMonth,
    day: parsedDay,
    precision: parsedPrecision,
    qualifier: parsedQualifier,
  );
}