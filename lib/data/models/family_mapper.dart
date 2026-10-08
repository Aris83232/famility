import 'package:drift/drift.dart';

import '../../domain/entities/family.dart' as domain;
import '../database/app_database.dart' as db;

extension FamilyDataMapper on db.Family {
  domain.Family toDomain() {
    return domain.Family(
      id: id,
      name: name,
      createdAt: createdAt,
      updatedAt: updatedAt,
      deletedAt: deletedAt,
    );
  }
}

extension FamilyDomainMapper on domain.Family {
  db.FamiliesCompanion toCompanion() {
    return db.FamiliesCompanion(
      id: Value(id),
      name: Value(name),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: Value(deletedAt),
    );
  }
}
