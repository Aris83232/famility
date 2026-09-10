import 'package:drift/drift.dart';

import '../../domain/entities/partner_relationship.dart' as domain;
import '../../domain/enums/confidence.dart';
import '../../domain/enums/partner_relationship_type.dart';
import '../database/app_database.dart' as db;

extension PartnerRelationshipDataMapper on db.PartnerRelationship {
  domain.PartnerRelationship toDomain() {
    return domain.PartnerRelationship(
      id: id,
      familyId: familyId,
      personAId: personAId,
      personBId: personBId,
      type: _typeFromString(type),
      confidence: _confidenceFromString(confidence),
      createdAt: createdAt,
      updatedAt: updatedAt,
      deletedAt: deletedAt,
    );
  }
}

extension PartnerRelationshipDomainMapper
    on domain.PartnerRelationship {
  db.PartnerRelationshipsCompanion toCompanion() {
    return db.PartnerRelationshipsCompanion(
      id: Value(id),
      familyId: Value(familyId),
      personAId: Value(personAId),
      personBId: Value(personBId),
      type: Value(type.name),
      confidence: Value(confidence.name),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: Value(deletedAt),
    );
  }
}

PartnerRelationshipType _typeFromString(String value) {
  return PartnerRelationshipType.values.firstWhere(
    (item) => item.name == value,
    orElse: () => PartnerRelationshipType.unknown,
  );
}

Confidence _confidenceFromString(String value) {
  return Confidence.values.firstWhere(
    (item) => item.name == value,
    orElse: () => Confidence.unknown,
  );
}