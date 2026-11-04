import 'package:drift/drift.dart';

class Families extends Table {
  TextColumn get id => text()();

  TextColumn get name => text().nullable()();

  DateTimeColumn get createdAt => dateTime()();

  DateTimeColumn get updatedAt => dateTime()();

  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class People extends Table {
  TextColumn get id => text()();

  TextColumn get familyId => text()();

  TextColumn get firstName => text().nullable()();

  TextColumn get middleName => text().nullable()();

  TextColumn get lastName => text().nullable()();

  TextColumn get displayName => text().nullable()();

  TextColumn get gender => text()();

  TextColumn get birthYear => text().nullable()();

  TextColumn get birthMonth => text().nullable()();

  TextColumn get birthDay => text().nullable()();

  TextColumn get birthPrecision => text()();

  TextColumn get birthQualifier => text()();

  TextColumn get deathYear => text().nullable()();

  TextColumn get deathMonth => text().nullable()();

  TextColumn get deathDay => text().nullable()();

  TextColumn get deathPrecision => text()();

  TextColumn get deathQualifier => text()();

  TextColumn get birthPlace => text().nullable()();

  TextColumn get deathPlace => text().nullable()();

  TextColumn get biography => text().nullable()();

  TextColumn get notes => text().nullable()();

  DateTimeColumn get createdAt => dateTime()();

  DateTimeColumn get updatedAt => dateTime()();

  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class PersonNicknames extends Table {
  TextColumn get id => text()();

  TextColumn get personId => text()();

  TextColumn get nickname => text()();

  DateTimeColumn get createdAt => dateTime()();

  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class ParentRelationships extends Table {
  TextColumn get id => text()();

  TextColumn get familyId => text()();

  TextColumn get parentId => text()();

  TextColumn get childId => text()();

  TextColumn get type => text()();

  TextColumn get role => text()();

  TextColumn get confidence => text()();

  DateTimeColumn get createdAt => dateTime()();

  DateTimeColumn get updatedAt => dateTime()();

  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class PartnerRelationships extends Table {
  TextColumn get id => text()();

  TextColumn get familyId => text()();

  TextColumn get personAId => text()();

  TextColumn get personBId => text()();

  TextColumn get type => text()();

  TextColumn get confidence => text()();

  DateTimeColumn get createdAt => dateTime()();

  DateTimeColumn get updatedAt => dateTime()();

  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class RelationshipEvents extends Table {
  TextColumn get id => text()();

  TextColumn get relationshipId => text()();

  TextColumn get type => text()();

  TextColumn get dateYear => text().nullable()();

  TextColumn get dateMonth => text().nullable()();

  TextColumn get dateDay => text().nullable()();

  TextColumn get datePrecision => text().nullable()();

  TextColumn get dateQualifier => text().nullable()();

  TextColumn get confidence => text()();

  TextColumn get notes => text().nullable()();

  DateTimeColumn get createdAt => dateTime()();

  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class HistoryEntries extends Table {
  TextColumn get id => text()();

  TextColumn get familyId => text()();

  TextColumn get action => text()();

  TextColumn get entityType => text()();

  TextColumn get entityId => text()();

  TextColumn get title => text()();

  TextColumn get description => text().nullable()();

  TextColumn get personId => text().nullable()();

  TextColumn get relatedPersonId => text().nullable()();

  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
