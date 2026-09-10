import 'package:drift/drift.dart';

import '../../domain/entities/person.dart' as domain;
import '../../domain/enums/date_precision.dart';
import '../../domain/enums/date_qualifier.dart';
import '../../domain/enums/gender.dart';
import '../../domain/value_objects/family_date.dart';
import '../database/app_database.dart' as db;

extension PersonDataMapper on db.PeopleData {
  domain.Person toDomain() {
    return domain.Person(
      id: id,
      familyId: familyId,
      firstName: firstName,
      middleName: middleName,
      lastName: lastName,
      displayName: displayName,
      gender: _genderFromString(gender),
      birthDate: _familyDateFromColumns(
        year: birthYear,
        month: birthMonth,
        day: birthDay,
        precision: birthPrecision,
        qualifier: birthQualifier,
      ),
      deathDate: _familyDateFromColumns(
        year: deathYear,
        month: deathMonth,
        day: deathDay,
        precision: deathPrecision,
        qualifier: deathQualifier,
      ),
      birthPlace: birthPlace,
      deathPlace: deathPlace,
      biography: biography,
      notes: notes,
      createdAt: createdAt,
      updatedAt: updatedAt,
      deletedAt: deletedAt,
    );
  }
}

extension PersonDomainMapper on domain.Person {
  db.PeopleCompanion toCompanion() {
    return db.PeopleCompanion(
      id: Value(id),
      familyId: Value(familyId),
      firstName: Value(firstName),
      middleName: Value(middleName),
      lastName: Value(lastName),
      displayName: Value(displayName),
      gender: Value(gender.name),
      birthYear: Value(birthDate?.year?.toString()),
      birthMonth: Value(birthDate?.month?.toString()),
      birthDay: Value(birthDate?.day?.toString()),
      birthPrecision: Value(
        birthDate?.precision.name ?? DatePrecision.year.name,
      ),
      birthQualifier: Value(
        birthDate?.qualifier.name ?? DateQualifier.unknown.name,
      ),
      deathYear: Value(deathDate?.year?.toString()),
      deathMonth: Value(deathDate?.month?.toString()),
      deathDay: Value(deathDate?.day?.toString()),
      deathPrecision: Value(
        deathDate?.precision.name ?? DatePrecision.year.name,
      ),
      deathQualifier: Value(
        deathDate?.qualifier.name ?? DateQualifier.unknown.name,
      ),
      birthPlace: Value(birthPlace),
      deathPlace: Value(deathPlace),
      biography: Value(biography),
      notes: Value(notes),
      isUnknownPerson: Value(isUnknownPerson),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: Value(deletedAt),
    );
  }
}

Gender _genderFromString(String value) {
  return Gender.values.firstWhere(
    (item) => item.name == value,
    orElse: () => Gender.unknown,
  );
}

FamilyDate? _familyDateFromColumns({
  required String? year,
  required String? month,
  required String? day,
  required String precision,
  required String qualifier,
}) {
  if (qualifier == DateQualifier.unknown.name &&
      year == null &&
      month == null &&
      day == null) {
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
    orElse: () => DateQualifier.unknown,
  );

  return FamilyDate(
    year: parsedYear,
    month: parsedMonth,
    day: parsedDay,
    precision: parsedPrecision,
    qualifier: parsedQualifier,
  );
}