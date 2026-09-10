import 'package:drift/drift.dart';

import '../../domain/entities/parent_relationship.dart' as domain;
import '../../domain/enums/confidence.dart';
import '../../domain/enums/parent_relationship_type.dart';
import '../../domain/enums/parent_role.dart';
import '../database/app_database.dart' as db;

extension ParentRelationshipDataMapper on db.ParentRelationship {
  domain.ParentRelationship toDomain() {
    return domain.ParentRelationship(
      id: id,
      familyId: familyId,
      parentId: parentId,
      childId: childId,
      type: _typeFromString(type),
      role: _roleFromString(role),
      confidence: _confidenceFromString(confidence),
      createdAt: createdAt,
      updatedAt: updatedAt,
      deletedAt: deletedAt,
    );
  }
}

extension ParentRelationshipDomainMapper
    on domain.ParentRelationship {
  db.ParentRelationshipsCompanion toCompanion() {
    return db.ParentRelationshipsCompanion(
      id: Value(id),
      familyId: Value(familyId),
      parentId: Value(parentId),
      childId: Value(childId),
      type: Value(type.name),
      role: Value(role.name),
      confidence: Value(confidence.name),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: Value(deletedAt),
    );
  }
}

ParentRelationshipType _typeFromString(String value) {
  return ParentRelationshipType.values.firstWhere(
    (item) => item.name == value,
    orElse: () => ParentRelationshipType.unknown,
  );
}

ParentRole _roleFromString(String value) {
  return ParentRole.values.firstWhere(
    (item) => item.name == value,
    orElse: () => ParentRole.unspecified,
  );
}

Confidence _confidenceFromString(String value) {
  return Confidence.values.firstWhere(
    (item) => item.name == value,
    orElse: () => Confidence.unknown,
  );
}