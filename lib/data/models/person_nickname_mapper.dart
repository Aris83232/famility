import 'package:drift/drift.dart';

import '../../domain/entities/person_nickname.dart' as domain;
import '../database/app_database.dart' as db;

extension PersonNicknameDataMapper on db.PersonNickname {
  domain.PersonNickname toDomain() {
    return domain.PersonNickname(
      id: id,
      personId: personId,
      nickname: nickname,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

extension PersonNicknameDomainMapper on domain.PersonNickname {
  db.PersonNicknamesCompanion toCompanion() {
    return db.PersonNicknamesCompanion(
      id: Value(id),
      personId: Value(personId),
      nickname: Value(nickname),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }
}
