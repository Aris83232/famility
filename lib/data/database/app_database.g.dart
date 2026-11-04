// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $FamiliesTable extends Families with TableInfo<$FamiliesTable, Family> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FamiliesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'families';
  @override
  VerificationContext validateIntegrity(
    Insertable<Family> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Family map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Family(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $FamiliesTable createAlias(String alias) {
    return $FamiliesTable(attachedDatabase, alias);
  }
}

class Family extends DataClass implements Insertable<Family> {
  final String id;
  final String? name;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const Family({
    required this.id,
    this.name,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || name != null) {
      map['name'] = Variable<String>(name);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  FamiliesCompanion toCompanion(bool nullToAbsent) {
    return FamiliesCompanion(
      id: Value(id),
      name: name == null && nullToAbsent ? const Value.absent() : Value(name),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory Family.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Family(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String?>(json['name']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String?>(name),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  Family copyWith({
    String? id,
    Value<String?> name = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => Family(
    id: id ?? this.id,
    name: name.present ? name.value : this.name,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  Family copyWithCompanion(FamiliesCompanion data) {
    return Family(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Family(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, createdAt, updatedAt, deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Family &&
          other.id == this.id &&
          other.name == this.name &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class FamiliesCompanion extends UpdateCompanion<Family> {
  final Value<String> id;
  final Value<String?> name;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const FamiliesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FamiliesCompanion.insert({
    required String id,
    this.name = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Family> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FamiliesCompanion copyWith({
    Value<String>? id,
    Value<String?>? name,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return FamiliesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FamiliesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PeopleTable extends People with TableInfo<$PeopleTable, PeopleData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PeopleTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _familyIdMeta = const VerificationMeta(
    'familyId',
  );
  @override
  late final GeneratedColumn<String> familyId = GeneratedColumn<String>(
    'family_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _firstNameMeta = const VerificationMeta(
    'firstName',
  );
  @override
  late final GeneratedColumn<String> firstName = GeneratedColumn<String>(
    'first_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _middleNameMeta = const VerificationMeta(
    'middleName',
  );
  @override
  late final GeneratedColumn<String> middleName = GeneratedColumn<String>(
    'middle_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastNameMeta = const VerificationMeta(
    'lastName',
  );
  @override
  late final GeneratedColumn<String> lastName = GeneratedColumn<String>(
    'last_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _genderMeta = const VerificationMeta('gender');
  @override
  late final GeneratedColumn<String> gender = GeneratedColumn<String>(
    'gender',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _birthYearMeta = const VerificationMeta(
    'birthYear',
  );
  @override
  late final GeneratedColumn<String> birthYear = GeneratedColumn<String>(
    'birth_year',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _birthMonthMeta = const VerificationMeta(
    'birthMonth',
  );
  @override
  late final GeneratedColumn<String> birthMonth = GeneratedColumn<String>(
    'birth_month',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _birthDayMeta = const VerificationMeta(
    'birthDay',
  );
  @override
  late final GeneratedColumn<String> birthDay = GeneratedColumn<String>(
    'birth_day',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _birthPrecisionMeta = const VerificationMeta(
    'birthPrecision',
  );
  @override
  late final GeneratedColumn<String> birthPrecision = GeneratedColumn<String>(
    'birth_precision',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _birthQualifierMeta = const VerificationMeta(
    'birthQualifier',
  );
  @override
  late final GeneratedColumn<String> birthQualifier = GeneratedColumn<String>(
    'birth_qualifier',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deathYearMeta = const VerificationMeta(
    'deathYear',
  );
  @override
  late final GeneratedColumn<String> deathYear = GeneratedColumn<String>(
    'death_year',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deathMonthMeta = const VerificationMeta(
    'deathMonth',
  );
  @override
  late final GeneratedColumn<String> deathMonth = GeneratedColumn<String>(
    'death_month',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deathDayMeta = const VerificationMeta(
    'deathDay',
  );
  @override
  late final GeneratedColumn<String> deathDay = GeneratedColumn<String>(
    'death_day',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deathPrecisionMeta = const VerificationMeta(
    'deathPrecision',
  );
  @override
  late final GeneratedColumn<String> deathPrecision = GeneratedColumn<String>(
    'death_precision',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deathQualifierMeta = const VerificationMeta(
    'deathQualifier',
  );
  @override
  late final GeneratedColumn<String> deathQualifier = GeneratedColumn<String>(
    'death_qualifier',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _birthPlaceMeta = const VerificationMeta(
    'birthPlace',
  );
  @override
  late final GeneratedColumn<String> birthPlace = GeneratedColumn<String>(
    'birth_place',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deathPlaceMeta = const VerificationMeta(
    'deathPlace',
  );
  @override
  late final GeneratedColumn<String> deathPlace = GeneratedColumn<String>(
    'death_place',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _biographyMeta = const VerificationMeta(
    'biography',
  );
  @override
  late final GeneratedColumn<String> biography = GeneratedColumn<String>(
    'biography',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    familyId,
    firstName,
    middleName,
    lastName,
    displayName,
    gender,
    birthYear,
    birthMonth,
    birthDay,
    birthPrecision,
    birthQualifier,
    deathYear,
    deathMonth,
    deathDay,
    deathPrecision,
    deathQualifier,
    birthPlace,
    deathPlace,
    biography,
    notes,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'people';
  @override
  VerificationContext validateIntegrity(
    Insertable<PeopleData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('family_id')) {
      context.handle(
        _familyIdMeta,
        familyId.isAcceptableOrUnknown(data['family_id']!, _familyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_familyIdMeta);
    }
    if (data.containsKey('first_name')) {
      context.handle(
        _firstNameMeta,
        firstName.isAcceptableOrUnknown(data['first_name']!, _firstNameMeta),
      );
    }
    if (data.containsKey('middle_name')) {
      context.handle(
        _middleNameMeta,
        middleName.isAcceptableOrUnknown(data['middle_name']!, _middleNameMeta),
      );
    }
    if (data.containsKey('last_name')) {
      context.handle(
        _lastNameMeta,
        lastName.isAcceptableOrUnknown(data['last_name']!, _lastNameMeta),
      );
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    }
    if (data.containsKey('gender')) {
      context.handle(
        _genderMeta,
        gender.isAcceptableOrUnknown(data['gender']!, _genderMeta),
      );
    } else if (isInserting) {
      context.missing(_genderMeta);
    }
    if (data.containsKey('birth_year')) {
      context.handle(
        _birthYearMeta,
        birthYear.isAcceptableOrUnknown(data['birth_year']!, _birthYearMeta),
      );
    }
    if (data.containsKey('birth_month')) {
      context.handle(
        _birthMonthMeta,
        birthMonth.isAcceptableOrUnknown(data['birth_month']!, _birthMonthMeta),
      );
    }
    if (data.containsKey('birth_day')) {
      context.handle(
        _birthDayMeta,
        birthDay.isAcceptableOrUnknown(data['birth_day']!, _birthDayMeta),
      );
    }
    if (data.containsKey('birth_precision')) {
      context.handle(
        _birthPrecisionMeta,
        birthPrecision.isAcceptableOrUnknown(
          data['birth_precision']!,
          _birthPrecisionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_birthPrecisionMeta);
    }
    if (data.containsKey('birth_qualifier')) {
      context.handle(
        _birthQualifierMeta,
        birthQualifier.isAcceptableOrUnknown(
          data['birth_qualifier']!,
          _birthQualifierMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_birthQualifierMeta);
    }
    if (data.containsKey('death_year')) {
      context.handle(
        _deathYearMeta,
        deathYear.isAcceptableOrUnknown(data['death_year']!, _deathYearMeta),
      );
    }
    if (data.containsKey('death_month')) {
      context.handle(
        _deathMonthMeta,
        deathMonth.isAcceptableOrUnknown(data['death_month']!, _deathMonthMeta),
      );
    }
    if (data.containsKey('death_day')) {
      context.handle(
        _deathDayMeta,
        deathDay.isAcceptableOrUnknown(data['death_day']!, _deathDayMeta),
      );
    }
    if (data.containsKey('death_precision')) {
      context.handle(
        _deathPrecisionMeta,
        deathPrecision.isAcceptableOrUnknown(
          data['death_precision']!,
          _deathPrecisionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_deathPrecisionMeta);
    }
    if (data.containsKey('death_qualifier')) {
      context.handle(
        _deathQualifierMeta,
        deathQualifier.isAcceptableOrUnknown(
          data['death_qualifier']!,
          _deathQualifierMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_deathQualifierMeta);
    }
    if (data.containsKey('birth_place')) {
      context.handle(
        _birthPlaceMeta,
        birthPlace.isAcceptableOrUnknown(data['birth_place']!, _birthPlaceMeta),
      );
    }
    if (data.containsKey('death_place')) {
      context.handle(
        _deathPlaceMeta,
        deathPlace.isAcceptableOrUnknown(data['death_place']!, _deathPlaceMeta),
      );
    }
    if (data.containsKey('biography')) {
      context.handle(
        _biographyMeta,
        biography.isAcceptableOrUnknown(data['biography']!, _biographyMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PeopleData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PeopleData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      familyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}family_id'],
      )!,
      firstName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}first_name'],
      ),
      middleName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}middle_name'],
      ),
      lastName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_name'],
      ),
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      ),
      gender: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gender'],
      )!,
      birthYear: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}birth_year'],
      ),
      birthMonth: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}birth_month'],
      ),
      birthDay: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}birth_day'],
      ),
      birthPrecision: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}birth_precision'],
      )!,
      birthQualifier: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}birth_qualifier'],
      )!,
      deathYear: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}death_year'],
      ),
      deathMonth: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}death_month'],
      ),
      deathDay: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}death_day'],
      ),
      deathPrecision: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}death_precision'],
      )!,
      deathQualifier: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}death_qualifier'],
      )!,
      birthPlace: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}birth_place'],
      ),
      deathPlace: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}death_place'],
      ),
      biography: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}biography'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $PeopleTable createAlias(String alias) {
    return $PeopleTable(attachedDatabase, alias);
  }
}

class PeopleData extends DataClass implements Insertable<PeopleData> {
  final String id;
  final String familyId;
  final String? firstName;
  final String? middleName;
  final String? lastName;
  final String? displayName;
  final String gender;
  final String? birthYear;
  final String? birthMonth;
  final String? birthDay;
  final String birthPrecision;
  final String birthQualifier;
  final String? deathYear;
  final String? deathMonth;
  final String? deathDay;
  final String deathPrecision;
  final String deathQualifier;
  final String? birthPlace;
  final String? deathPlace;
  final String? biography;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const PeopleData({
    required this.id,
    required this.familyId,
    this.firstName,
    this.middleName,
    this.lastName,
    this.displayName,
    required this.gender,
    this.birthYear,
    this.birthMonth,
    this.birthDay,
    required this.birthPrecision,
    required this.birthQualifier,
    this.deathYear,
    this.deathMonth,
    this.deathDay,
    required this.deathPrecision,
    required this.deathQualifier,
    this.birthPlace,
    this.deathPlace,
    this.biography,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['family_id'] = Variable<String>(familyId);
    if (!nullToAbsent || firstName != null) {
      map['first_name'] = Variable<String>(firstName);
    }
    if (!nullToAbsent || middleName != null) {
      map['middle_name'] = Variable<String>(middleName);
    }
    if (!nullToAbsent || lastName != null) {
      map['last_name'] = Variable<String>(lastName);
    }
    if (!nullToAbsent || displayName != null) {
      map['display_name'] = Variable<String>(displayName);
    }
    map['gender'] = Variable<String>(gender);
    if (!nullToAbsent || birthYear != null) {
      map['birth_year'] = Variable<String>(birthYear);
    }
    if (!nullToAbsent || birthMonth != null) {
      map['birth_month'] = Variable<String>(birthMonth);
    }
    if (!nullToAbsent || birthDay != null) {
      map['birth_day'] = Variable<String>(birthDay);
    }
    map['birth_precision'] = Variable<String>(birthPrecision);
    map['birth_qualifier'] = Variable<String>(birthQualifier);
    if (!nullToAbsent || deathYear != null) {
      map['death_year'] = Variable<String>(deathYear);
    }
    if (!nullToAbsent || deathMonth != null) {
      map['death_month'] = Variable<String>(deathMonth);
    }
    if (!nullToAbsent || deathDay != null) {
      map['death_day'] = Variable<String>(deathDay);
    }
    map['death_precision'] = Variable<String>(deathPrecision);
    map['death_qualifier'] = Variable<String>(deathQualifier);
    if (!nullToAbsent || birthPlace != null) {
      map['birth_place'] = Variable<String>(birthPlace);
    }
    if (!nullToAbsent || deathPlace != null) {
      map['death_place'] = Variable<String>(deathPlace);
    }
    if (!nullToAbsent || biography != null) {
      map['biography'] = Variable<String>(biography);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  PeopleCompanion toCompanion(bool nullToAbsent) {
    return PeopleCompanion(
      id: Value(id),
      familyId: Value(familyId),
      firstName: firstName == null && nullToAbsent
          ? const Value.absent()
          : Value(firstName),
      middleName: middleName == null && nullToAbsent
          ? const Value.absent()
          : Value(middleName),
      lastName: lastName == null && nullToAbsent
          ? const Value.absent()
          : Value(lastName),
      displayName: displayName == null && nullToAbsent
          ? const Value.absent()
          : Value(displayName),
      gender: Value(gender),
      birthYear: birthYear == null && nullToAbsent
          ? const Value.absent()
          : Value(birthYear),
      birthMonth: birthMonth == null && nullToAbsent
          ? const Value.absent()
          : Value(birthMonth),
      birthDay: birthDay == null && nullToAbsent
          ? const Value.absent()
          : Value(birthDay),
      birthPrecision: Value(birthPrecision),
      birthQualifier: Value(birthQualifier),
      deathYear: deathYear == null && nullToAbsent
          ? const Value.absent()
          : Value(deathYear),
      deathMonth: deathMonth == null && nullToAbsent
          ? const Value.absent()
          : Value(deathMonth),
      deathDay: deathDay == null && nullToAbsent
          ? const Value.absent()
          : Value(deathDay),
      deathPrecision: Value(deathPrecision),
      deathQualifier: Value(deathQualifier),
      birthPlace: birthPlace == null && nullToAbsent
          ? const Value.absent()
          : Value(birthPlace),
      deathPlace: deathPlace == null && nullToAbsent
          ? const Value.absent()
          : Value(deathPlace),
      biography: biography == null && nullToAbsent
          ? const Value.absent()
          : Value(biography),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory PeopleData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PeopleData(
      id: serializer.fromJson<String>(json['id']),
      familyId: serializer.fromJson<String>(json['familyId']),
      firstName: serializer.fromJson<String?>(json['firstName']),
      middleName: serializer.fromJson<String?>(json['middleName']),
      lastName: serializer.fromJson<String?>(json['lastName']),
      displayName: serializer.fromJson<String?>(json['displayName']),
      gender: serializer.fromJson<String>(json['gender']),
      birthYear: serializer.fromJson<String?>(json['birthYear']),
      birthMonth: serializer.fromJson<String?>(json['birthMonth']),
      birthDay: serializer.fromJson<String?>(json['birthDay']),
      birthPrecision: serializer.fromJson<String>(json['birthPrecision']),
      birthQualifier: serializer.fromJson<String>(json['birthQualifier']),
      deathYear: serializer.fromJson<String?>(json['deathYear']),
      deathMonth: serializer.fromJson<String?>(json['deathMonth']),
      deathDay: serializer.fromJson<String?>(json['deathDay']),
      deathPrecision: serializer.fromJson<String>(json['deathPrecision']),
      deathQualifier: serializer.fromJson<String>(json['deathQualifier']),
      birthPlace: serializer.fromJson<String?>(json['birthPlace']),
      deathPlace: serializer.fromJson<String?>(json['deathPlace']),
      biography: serializer.fromJson<String?>(json['biography']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'familyId': serializer.toJson<String>(familyId),
      'firstName': serializer.toJson<String?>(firstName),
      'middleName': serializer.toJson<String?>(middleName),
      'lastName': serializer.toJson<String?>(lastName),
      'displayName': serializer.toJson<String?>(displayName),
      'gender': serializer.toJson<String>(gender),
      'birthYear': serializer.toJson<String?>(birthYear),
      'birthMonth': serializer.toJson<String?>(birthMonth),
      'birthDay': serializer.toJson<String?>(birthDay),
      'birthPrecision': serializer.toJson<String>(birthPrecision),
      'birthQualifier': serializer.toJson<String>(birthQualifier),
      'deathYear': serializer.toJson<String?>(deathYear),
      'deathMonth': serializer.toJson<String?>(deathMonth),
      'deathDay': serializer.toJson<String?>(deathDay),
      'deathPrecision': serializer.toJson<String>(deathPrecision),
      'deathQualifier': serializer.toJson<String>(deathQualifier),
      'birthPlace': serializer.toJson<String?>(birthPlace),
      'deathPlace': serializer.toJson<String?>(deathPlace),
      'biography': serializer.toJson<String?>(biography),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  PeopleData copyWith({
    String? id,
    String? familyId,
    Value<String?> firstName = const Value.absent(),
    Value<String?> middleName = const Value.absent(),
    Value<String?> lastName = const Value.absent(),
    Value<String?> displayName = const Value.absent(),
    String? gender,
    Value<String?> birthYear = const Value.absent(),
    Value<String?> birthMonth = const Value.absent(),
    Value<String?> birthDay = const Value.absent(),
    String? birthPrecision,
    String? birthQualifier,
    Value<String?> deathYear = const Value.absent(),
    Value<String?> deathMonth = const Value.absent(),
    Value<String?> deathDay = const Value.absent(),
    String? deathPrecision,
    String? deathQualifier,
    Value<String?> birthPlace = const Value.absent(),
    Value<String?> deathPlace = const Value.absent(),
    Value<String?> biography = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => PeopleData(
    id: id ?? this.id,
    familyId: familyId ?? this.familyId,
    firstName: firstName.present ? firstName.value : this.firstName,
    middleName: middleName.present ? middleName.value : this.middleName,
    lastName: lastName.present ? lastName.value : this.lastName,
    displayName: displayName.present ? displayName.value : this.displayName,
    gender: gender ?? this.gender,
    birthYear: birthYear.present ? birthYear.value : this.birthYear,
    birthMonth: birthMonth.present ? birthMonth.value : this.birthMonth,
    birthDay: birthDay.present ? birthDay.value : this.birthDay,
    birthPrecision: birthPrecision ?? this.birthPrecision,
    birthQualifier: birthQualifier ?? this.birthQualifier,
    deathYear: deathYear.present ? deathYear.value : this.deathYear,
    deathMonth: deathMonth.present ? deathMonth.value : this.deathMonth,
    deathDay: deathDay.present ? deathDay.value : this.deathDay,
    deathPrecision: deathPrecision ?? this.deathPrecision,
    deathQualifier: deathQualifier ?? this.deathQualifier,
    birthPlace: birthPlace.present ? birthPlace.value : this.birthPlace,
    deathPlace: deathPlace.present ? deathPlace.value : this.deathPlace,
    biography: biography.present ? biography.value : this.biography,
    notes: notes.present ? notes.value : this.notes,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  PeopleData copyWithCompanion(PeopleCompanion data) {
    return PeopleData(
      id: data.id.present ? data.id.value : this.id,
      familyId: data.familyId.present ? data.familyId.value : this.familyId,
      firstName: data.firstName.present ? data.firstName.value : this.firstName,
      middleName: data.middleName.present
          ? data.middleName.value
          : this.middleName,
      lastName: data.lastName.present ? data.lastName.value : this.lastName,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      gender: data.gender.present ? data.gender.value : this.gender,
      birthYear: data.birthYear.present ? data.birthYear.value : this.birthYear,
      birthMonth: data.birthMonth.present
          ? data.birthMonth.value
          : this.birthMonth,
      birthDay: data.birthDay.present ? data.birthDay.value : this.birthDay,
      birthPrecision: data.birthPrecision.present
          ? data.birthPrecision.value
          : this.birthPrecision,
      birthQualifier: data.birthQualifier.present
          ? data.birthQualifier.value
          : this.birthQualifier,
      deathYear: data.deathYear.present ? data.deathYear.value : this.deathYear,
      deathMonth: data.deathMonth.present
          ? data.deathMonth.value
          : this.deathMonth,
      deathDay: data.deathDay.present ? data.deathDay.value : this.deathDay,
      deathPrecision: data.deathPrecision.present
          ? data.deathPrecision.value
          : this.deathPrecision,
      deathQualifier: data.deathQualifier.present
          ? data.deathQualifier.value
          : this.deathQualifier,
      birthPlace: data.birthPlace.present
          ? data.birthPlace.value
          : this.birthPlace,
      deathPlace: data.deathPlace.present
          ? data.deathPlace.value
          : this.deathPlace,
      biography: data.biography.present ? data.biography.value : this.biography,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PeopleData(')
          ..write('id: $id, ')
          ..write('familyId: $familyId, ')
          ..write('firstName: $firstName, ')
          ..write('middleName: $middleName, ')
          ..write('lastName: $lastName, ')
          ..write('displayName: $displayName, ')
          ..write('gender: $gender, ')
          ..write('birthYear: $birthYear, ')
          ..write('birthMonth: $birthMonth, ')
          ..write('birthDay: $birthDay, ')
          ..write('birthPrecision: $birthPrecision, ')
          ..write('birthQualifier: $birthQualifier, ')
          ..write('deathYear: $deathYear, ')
          ..write('deathMonth: $deathMonth, ')
          ..write('deathDay: $deathDay, ')
          ..write('deathPrecision: $deathPrecision, ')
          ..write('deathQualifier: $deathQualifier, ')
          ..write('birthPlace: $birthPlace, ')
          ..write('deathPlace: $deathPlace, ')
          ..write('biography: $biography, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    familyId,
    firstName,
    middleName,
    lastName,
    displayName,
    gender,
    birthYear,
    birthMonth,
    birthDay,
    birthPrecision,
    birthQualifier,
    deathYear,
    deathMonth,
    deathDay,
    deathPrecision,
    deathQualifier,
    birthPlace,
    deathPlace,
    biography,
    notes,
    createdAt,
    updatedAt,
    deletedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PeopleData &&
          other.id == this.id &&
          other.familyId == this.familyId &&
          other.firstName == this.firstName &&
          other.middleName == this.middleName &&
          other.lastName == this.lastName &&
          other.displayName == this.displayName &&
          other.gender == this.gender &&
          other.birthYear == this.birthYear &&
          other.birthMonth == this.birthMonth &&
          other.birthDay == this.birthDay &&
          other.birthPrecision == this.birthPrecision &&
          other.birthQualifier == this.birthQualifier &&
          other.deathYear == this.deathYear &&
          other.deathMonth == this.deathMonth &&
          other.deathDay == this.deathDay &&
          other.deathPrecision == this.deathPrecision &&
          other.deathQualifier == this.deathQualifier &&
          other.birthPlace == this.birthPlace &&
          other.deathPlace == this.deathPlace &&
          other.biography == this.biography &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class PeopleCompanion extends UpdateCompanion<PeopleData> {
  final Value<String> id;
  final Value<String> familyId;
  final Value<String?> firstName;
  final Value<String?> middleName;
  final Value<String?> lastName;
  final Value<String?> displayName;
  final Value<String> gender;
  final Value<String?> birthYear;
  final Value<String?> birthMonth;
  final Value<String?> birthDay;
  final Value<String> birthPrecision;
  final Value<String> birthQualifier;
  final Value<String?> deathYear;
  final Value<String?> deathMonth;
  final Value<String?> deathDay;
  final Value<String> deathPrecision;
  final Value<String> deathQualifier;
  final Value<String?> birthPlace;
  final Value<String?> deathPlace;
  final Value<String?> biography;
  final Value<String?> notes;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const PeopleCompanion({
    this.id = const Value.absent(),
    this.familyId = const Value.absent(),
    this.firstName = const Value.absent(),
    this.middleName = const Value.absent(),
    this.lastName = const Value.absent(),
    this.displayName = const Value.absent(),
    this.gender = const Value.absent(),
    this.birthYear = const Value.absent(),
    this.birthMonth = const Value.absent(),
    this.birthDay = const Value.absent(),
    this.birthPrecision = const Value.absent(),
    this.birthQualifier = const Value.absent(),
    this.deathYear = const Value.absent(),
    this.deathMonth = const Value.absent(),
    this.deathDay = const Value.absent(),
    this.deathPrecision = const Value.absent(),
    this.deathQualifier = const Value.absent(),
    this.birthPlace = const Value.absent(),
    this.deathPlace = const Value.absent(),
    this.biography = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PeopleCompanion.insert({
    required String id,
    required String familyId,
    this.firstName = const Value.absent(),
    this.middleName = const Value.absent(),
    this.lastName = const Value.absent(),
    this.displayName = const Value.absent(),
    required String gender,
    this.birthYear = const Value.absent(),
    this.birthMonth = const Value.absent(),
    this.birthDay = const Value.absent(),
    required String birthPrecision,
    required String birthQualifier,
    this.deathYear = const Value.absent(),
    this.deathMonth = const Value.absent(),
    this.deathDay = const Value.absent(),
    required String deathPrecision,
    required String deathQualifier,
    this.birthPlace = const Value.absent(),
    this.deathPlace = const Value.absent(),
    this.biography = const Value.absent(),
    this.notes = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       familyId = Value(familyId),
       gender = Value(gender),
       birthPrecision = Value(birthPrecision),
       birthQualifier = Value(birthQualifier),
       deathPrecision = Value(deathPrecision),
       deathQualifier = Value(deathQualifier),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<PeopleData> custom({
    Expression<String>? id,
    Expression<String>? familyId,
    Expression<String>? firstName,
    Expression<String>? middleName,
    Expression<String>? lastName,
    Expression<String>? displayName,
    Expression<String>? gender,
    Expression<String>? birthYear,
    Expression<String>? birthMonth,
    Expression<String>? birthDay,
    Expression<String>? birthPrecision,
    Expression<String>? birthQualifier,
    Expression<String>? deathYear,
    Expression<String>? deathMonth,
    Expression<String>? deathDay,
    Expression<String>? deathPrecision,
    Expression<String>? deathQualifier,
    Expression<String>? birthPlace,
    Expression<String>? deathPlace,
    Expression<String>? biography,
    Expression<String>? notes,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (familyId != null) 'family_id': familyId,
      if (firstName != null) 'first_name': firstName,
      if (middleName != null) 'middle_name': middleName,
      if (lastName != null) 'last_name': lastName,
      if (displayName != null) 'display_name': displayName,
      if (gender != null) 'gender': gender,
      if (birthYear != null) 'birth_year': birthYear,
      if (birthMonth != null) 'birth_month': birthMonth,
      if (birthDay != null) 'birth_day': birthDay,
      if (birthPrecision != null) 'birth_precision': birthPrecision,
      if (birthQualifier != null) 'birth_qualifier': birthQualifier,
      if (deathYear != null) 'death_year': deathYear,
      if (deathMonth != null) 'death_month': deathMonth,
      if (deathDay != null) 'death_day': deathDay,
      if (deathPrecision != null) 'death_precision': deathPrecision,
      if (deathQualifier != null) 'death_qualifier': deathQualifier,
      if (birthPlace != null) 'birth_place': birthPlace,
      if (deathPlace != null) 'death_place': deathPlace,
      if (biography != null) 'biography': biography,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PeopleCompanion copyWith({
    Value<String>? id,
    Value<String>? familyId,
    Value<String?>? firstName,
    Value<String?>? middleName,
    Value<String?>? lastName,
    Value<String?>? displayName,
    Value<String>? gender,
    Value<String?>? birthYear,
    Value<String?>? birthMonth,
    Value<String?>? birthDay,
    Value<String>? birthPrecision,
    Value<String>? birthQualifier,
    Value<String?>? deathYear,
    Value<String?>? deathMonth,
    Value<String?>? deathDay,
    Value<String>? deathPrecision,
    Value<String>? deathQualifier,
    Value<String?>? birthPlace,
    Value<String?>? deathPlace,
    Value<String?>? biography,
    Value<String?>? notes,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return PeopleCompanion(
      id: id ?? this.id,
      familyId: familyId ?? this.familyId,
      firstName: firstName ?? this.firstName,
      middleName: middleName ?? this.middleName,
      lastName: lastName ?? this.lastName,
      displayName: displayName ?? this.displayName,
      gender: gender ?? this.gender,
      birthYear: birthYear ?? this.birthYear,
      birthMonth: birthMonth ?? this.birthMonth,
      birthDay: birthDay ?? this.birthDay,
      birthPrecision: birthPrecision ?? this.birthPrecision,
      birthQualifier: birthQualifier ?? this.birthQualifier,
      deathYear: deathYear ?? this.deathYear,
      deathMonth: deathMonth ?? this.deathMonth,
      deathDay: deathDay ?? this.deathDay,
      deathPrecision: deathPrecision ?? this.deathPrecision,
      deathQualifier: deathQualifier ?? this.deathQualifier,
      birthPlace: birthPlace ?? this.birthPlace,
      deathPlace: deathPlace ?? this.deathPlace,
      biography: biography ?? this.biography,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (familyId.present) {
      map['family_id'] = Variable<String>(familyId.value);
    }
    if (firstName.present) {
      map['first_name'] = Variable<String>(firstName.value);
    }
    if (middleName.present) {
      map['middle_name'] = Variable<String>(middleName.value);
    }
    if (lastName.present) {
      map['last_name'] = Variable<String>(lastName.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (gender.present) {
      map['gender'] = Variable<String>(gender.value);
    }
    if (birthYear.present) {
      map['birth_year'] = Variable<String>(birthYear.value);
    }
    if (birthMonth.present) {
      map['birth_month'] = Variable<String>(birthMonth.value);
    }
    if (birthDay.present) {
      map['birth_day'] = Variable<String>(birthDay.value);
    }
    if (birthPrecision.present) {
      map['birth_precision'] = Variable<String>(birthPrecision.value);
    }
    if (birthQualifier.present) {
      map['birth_qualifier'] = Variable<String>(birthQualifier.value);
    }
    if (deathYear.present) {
      map['death_year'] = Variable<String>(deathYear.value);
    }
    if (deathMonth.present) {
      map['death_month'] = Variable<String>(deathMonth.value);
    }
    if (deathDay.present) {
      map['death_day'] = Variable<String>(deathDay.value);
    }
    if (deathPrecision.present) {
      map['death_precision'] = Variable<String>(deathPrecision.value);
    }
    if (deathQualifier.present) {
      map['death_qualifier'] = Variable<String>(deathQualifier.value);
    }
    if (birthPlace.present) {
      map['birth_place'] = Variable<String>(birthPlace.value);
    }
    if (deathPlace.present) {
      map['death_place'] = Variable<String>(deathPlace.value);
    }
    if (biography.present) {
      map['biography'] = Variable<String>(biography.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PeopleCompanion(')
          ..write('id: $id, ')
          ..write('familyId: $familyId, ')
          ..write('firstName: $firstName, ')
          ..write('middleName: $middleName, ')
          ..write('lastName: $lastName, ')
          ..write('displayName: $displayName, ')
          ..write('gender: $gender, ')
          ..write('birthYear: $birthYear, ')
          ..write('birthMonth: $birthMonth, ')
          ..write('birthDay: $birthDay, ')
          ..write('birthPrecision: $birthPrecision, ')
          ..write('birthQualifier: $birthQualifier, ')
          ..write('deathYear: $deathYear, ')
          ..write('deathMonth: $deathMonth, ')
          ..write('deathDay: $deathDay, ')
          ..write('deathPrecision: $deathPrecision, ')
          ..write('deathQualifier: $deathQualifier, ')
          ..write('birthPlace: $birthPlace, ')
          ..write('deathPlace: $deathPlace, ')
          ..write('biography: $biography, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ParentRelationshipsTable extends ParentRelationships
    with TableInfo<$ParentRelationshipsTable, ParentRelationship> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ParentRelationshipsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _familyIdMeta = const VerificationMeta(
    'familyId',
  );
  @override
  late final GeneratedColumn<String> familyId = GeneratedColumn<String>(
    'family_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _parentIdMeta = const VerificationMeta(
    'parentId',
  );
  @override
  late final GeneratedColumn<String> parentId = GeneratedColumn<String>(
    'parent_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _childIdMeta = const VerificationMeta(
    'childId',
  );
  @override
  late final GeneratedColumn<String> childId = GeneratedColumn<String>(
    'child_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _confidenceMeta = const VerificationMeta(
    'confidence',
  );
  @override
  late final GeneratedColumn<String> confidence = GeneratedColumn<String>(
    'confidence',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    familyId,
    parentId,
    childId,
    type,
    role,
    confidence,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'parent_relationships';
  @override
  VerificationContext validateIntegrity(
    Insertable<ParentRelationship> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('family_id')) {
      context.handle(
        _familyIdMeta,
        familyId.isAcceptableOrUnknown(data['family_id']!, _familyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_familyIdMeta);
    }
    if (data.containsKey('parent_id')) {
      context.handle(
        _parentIdMeta,
        parentId.isAcceptableOrUnknown(data['parent_id']!, _parentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_parentIdMeta);
    }
    if (data.containsKey('child_id')) {
      context.handle(
        _childIdMeta,
        childId.isAcceptableOrUnknown(data['child_id']!, _childIdMeta),
      );
    } else if (isInserting) {
      context.missing(_childIdMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('confidence')) {
      context.handle(
        _confidenceMeta,
        confidence.isAcceptableOrUnknown(data['confidence']!, _confidenceMeta),
      );
    } else if (isInserting) {
      context.missing(_confidenceMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ParentRelationship map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ParentRelationship(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      familyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}family_id'],
      )!,
      parentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parent_id'],
      )!,
      childId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}child_id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      confidence: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}confidence'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $ParentRelationshipsTable createAlias(String alias) {
    return $ParentRelationshipsTable(attachedDatabase, alias);
  }
}

class ParentRelationship extends DataClass
    implements Insertable<ParentRelationship> {
  final String id;
  final String familyId;
  final String parentId;
  final String childId;
  final String type;
  final String role;
  final String confidence;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const ParentRelationship({
    required this.id,
    required this.familyId,
    required this.parentId,
    required this.childId,
    required this.type,
    required this.role,
    required this.confidence,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['family_id'] = Variable<String>(familyId);
    map['parent_id'] = Variable<String>(parentId);
    map['child_id'] = Variable<String>(childId);
    map['type'] = Variable<String>(type);
    map['role'] = Variable<String>(role);
    map['confidence'] = Variable<String>(confidence);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  ParentRelationshipsCompanion toCompanion(bool nullToAbsent) {
    return ParentRelationshipsCompanion(
      id: Value(id),
      familyId: Value(familyId),
      parentId: Value(parentId),
      childId: Value(childId),
      type: Value(type),
      role: Value(role),
      confidence: Value(confidence),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory ParentRelationship.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ParentRelationship(
      id: serializer.fromJson<String>(json['id']),
      familyId: serializer.fromJson<String>(json['familyId']),
      parentId: serializer.fromJson<String>(json['parentId']),
      childId: serializer.fromJson<String>(json['childId']),
      type: serializer.fromJson<String>(json['type']),
      role: serializer.fromJson<String>(json['role']),
      confidence: serializer.fromJson<String>(json['confidence']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'familyId': serializer.toJson<String>(familyId),
      'parentId': serializer.toJson<String>(parentId),
      'childId': serializer.toJson<String>(childId),
      'type': serializer.toJson<String>(type),
      'role': serializer.toJson<String>(role),
      'confidence': serializer.toJson<String>(confidence),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  ParentRelationship copyWith({
    String? id,
    String? familyId,
    String? parentId,
    String? childId,
    String? type,
    String? role,
    String? confidence,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => ParentRelationship(
    id: id ?? this.id,
    familyId: familyId ?? this.familyId,
    parentId: parentId ?? this.parentId,
    childId: childId ?? this.childId,
    type: type ?? this.type,
    role: role ?? this.role,
    confidence: confidence ?? this.confidence,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  ParentRelationship copyWithCompanion(ParentRelationshipsCompanion data) {
    return ParentRelationship(
      id: data.id.present ? data.id.value : this.id,
      familyId: data.familyId.present ? data.familyId.value : this.familyId,
      parentId: data.parentId.present ? data.parentId.value : this.parentId,
      childId: data.childId.present ? data.childId.value : this.childId,
      type: data.type.present ? data.type.value : this.type,
      role: data.role.present ? data.role.value : this.role,
      confidence: data.confidence.present
          ? data.confidence.value
          : this.confidence,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ParentRelationship(')
          ..write('id: $id, ')
          ..write('familyId: $familyId, ')
          ..write('parentId: $parentId, ')
          ..write('childId: $childId, ')
          ..write('type: $type, ')
          ..write('role: $role, ')
          ..write('confidence: $confidence, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    familyId,
    parentId,
    childId,
    type,
    role,
    confidence,
    createdAt,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ParentRelationship &&
          other.id == this.id &&
          other.familyId == this.familyId &&
          other.parentId == this.parentId &&
          other.childId == this.childId &&
          other.type == this.type &&
          other.role == this.role &&
          other.confidence == this.confidence &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class ParentRelationshipsCompanion extends UpdateCompanion<ParentRelationship> {
  final Value<String> id;
  final Value<String> familyId;
  final Value<String> parentId;
  final Value<String> childId;
  final Value<String> type;
  final Value<String> role;
  final Value<String> confidence;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const ParentRelationshipsCompanion({
    this.id = const Value.absent(),
    this.familyId = const Value.absent(),
    this.parentId = const Value.absent(),
    this.childId = const Value.absent(),
    this.type = const Value.absent(),
    this.role = const Value.absent(),
    this.confidence = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ParentRelationshipsCompanion.insert({
    required String id,
    required String familyId,
    required String parentId,
    required String childId,
    required String type,
    required String role,
    required String confidence,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       familyId = Value(familyId),
       parentId = Value(parentId),
       childId = Value(childId),
       type = Value(type),
       role = Value(role),
       confidence = Value(confidence),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<ParentRelationship> custom({
    Expression<String>? id,
    Expression<String>? familyId,
    Expression<String>? parentId,
    Expression<String>? childId,
    Expression<String>? type,
    Expression<String>? role,
    Expression<String>? confidence,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (familyId != null) 'family_id': familyId,
      if (parentId != null) 'parent_id': parentId,
      if (childId != null) 'child_id': childId,
      if (type != null) 'type': type,
      if (role != null) 'role': role,
      if (confidence != null) 'confidence': confidence,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ParentRelationshipsCompanion copyWith({
    Value<String>? id,
    Value<String>? familyId,
    Value<String>? parentId,
    Value<String>? childId,
    Value<String>? type,
    Value<String>? role,
    Value<String>? confidence,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return ParentRelationshipsCompanion(
      id: id ?? this.id,
      familyId: familyId ?? this.familyId,
      parentId: parentId ?? this.parentId,
      childId: childId ?? this.childId,
      type: type ?? this.type,
      role: role ?? this.role,
      confidence: confidence ?? this.confidence,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (familyId.present) {
      map['family_id'] = Variable<String>(familyId.value);
    }
    if (parentId.present) {
      map['parent_id'] = Variable<String>(parentId.value);
    }
    if (childId.present) {
      map['child_id'] = Variable<String>(childId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (confidence.present) {
      map['confidence'] = Variable<String>(confidence.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ParentRelationshipsCompanion(')
          ..write('id: $id, ')
          ..write('familyId: $familyId, ')
          ..write('parentId: $parentId, ')
          ..write('childId: $childId, ')
          ..write('type: $type, ')
          ..write('role: $role, ')
          ..write('confidence: $confidence, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PartnerRelationshipsTable extends PartnerRelationships
    with TableInfo<$PartnerRelationshipsTable, PartnerRelationship> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PartnerRelationshipsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _familyIdMeta = const VerificationMeta(
    'familyId',
  );
  @override
  late final GeneratedColumn<String> familyId = GeneratedColumn<String>(
    'family_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _personAIdMeta = const VerificationMeta(
    'personAId',
  );
  @override
  late final GeneratedColumn<String> personAId = GeneratedColumn<String>(
    'person_a_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _personBIdMeta = const VerificationMeta(
    'personBId',
  );
  @override
  late final GeneratedColumn<String> personBId = GeneratedColumn<String>(
    'person_b_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _confidenceMeta = const VerificationMeta(
    'confidence',
  );
  @override
  late final GeneratedColumn<String> confidence = GeneratedColumn<String>(
    'confidence',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    familyId,
    personAId,
    personBId,
    type,
    confidence,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'partner_relationships';
  @override
  VerificationContext validateIntegrity(
    Insertable<PartnerRelationship> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('family_id')) {
      context.handle(
        _familyIdMeta,
        familyId.isAcceptableOrUnknown(data['family_id']!, _familyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_familyIdMeta);
    }
    if (data.containsKey('person_a_id')) {
      context.handle(
        _personAIdMeta,
        personAId.isAcceptableOrUnknown(data['person_a_id']!, _personAIdMeta),
      );
    } else if (isInserting) {
      context.missing(_personAIdMeta);
    }
    if (data.containsKey('person_b_id')) {
      context.handle(
        _personBIdMeta,
        personBId.isAcceptableOrUnknown(data['person_b_id']!, _personBIdMeta),
      );
    } else if (isInserting) {
      context.missing(_personBIdMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('confidence')) {
      context.handle(
        _confidenceMeta,
        confidence.isAcceptableOrUnknown(data['confidence']!, _confidenceMeta),
      );
    } else if (isInserting) {
      context.missing(_confidenceMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PartnerRelationship map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PartnerRelationship(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      familyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}family_id'],
      )!,
      personAId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}person_a_id'],
      )!,
      personBId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}person_b_id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      confidence: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}confidence'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $PartnerRelationshipsTable createAlias(String alias) {
    return $PartnerRelationshipsTable(attachedDatabase, alias);
  }
}

class PartnerRelationship extends DataClass
    implements Insertable<PartnerRelationship> {
  final String id;
  final String familyId;
  final String personAId;
  final String personBId;
  final String type;
  final String confidence;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const PartnerRelationship({
    required this.id,
    required this.familyId,
    required this.personAId,
    required this.personBId,
    required this.type,
    required this.confidence,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['family_id'] = Variable<String>(familyId);
    map['person_a_id'] = Variable<String>(personAId);
    map['person_b_id'] = Variable<String>(personBId);
    map['type'] = Variable<String>(type);
    map['confidence'] = Variable<String>(confidence);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  PartnerRelationshipsCompanion toCompanion(bool nullToAbsent) {
    return PartnerRelationshipsCompanion(
      id: Value(id),
      familyId: Value(familyId),
      personAId: Value(personAId),
      personBId: Value(personBId),
      type: Value(type),
      confidence: Value(confidence),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory PartnerRelationship.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PartnerRelationship(
      id: serializer.fromJson<String>(json['id']),
      familyId: serializer.fromJson<String>(json['familyId']),
      personAId: serializer.fromJson<String>(json['personAId']),
      personBId: serializer.fromJson<String>(json['personBId']),
      type: serializer.fromJson<String>(json['type']),
      confidence: serializer.fromJson<String>(json['confidence']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'familyId': serializer.toJson<String>(familyId),
      'personAId': serializer.toJson<String>(personAId),
      'personBId': serializer.toJson<String>(personBId),
      'type': serializer.toJson<String>(type),
      'confidence': serializer.toJson<String>(confidence),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  PartnerRelationship copyWith({
    String? id,
    String? familyId,
    String? personAId,
    String? personBId,
    String? type,
    String? confidence,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => PartnerRelationship(
    id: id ?? this.id,
    familyId: familyId ?? this.familyId,
    personAId: personAId ?? this.personAId,
    personBId: personBId ?? this.personBId,
    type: type ?? this.type,
    confidence: confidence ?? this.confidence,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  PartnerRelationship copyWithCompanion(PartnerRelationshipsCompanion data) {
    return PartnerRelationship(
      id: data.id.present ? data.id.value : this.id,
      familyId: data.familyId.present ? data.familyId.value : this.familyId,
      personAId: data.personAId.present ? data.personAId.value : this.personAId,
      personBId: data.personBId.present ? data.personBId.value : this.personBId,
      type: data.type.present ? data.type.value : this.type,
      confidence: data.confidence.present
          ? data.confidence.value
          : this.confidence,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PartnerRelationship(')
          ..write('id: $id, ')
          ..write('familyId: $familyId, ')
          ..write('personAId: $personAId, ')
          ..write('personBId: $personBId, ')
          ..write('type: $type, ')
          ..write('confidence: $confidence, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    familyId,
    personAId,
    personBId,
    type,
    confidence,
    createdAt,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PartnerRelationship &&
          other.id == this.id &&
          other.familyId == this.familyId &&
          other.personAId == this.personAId &&
          other.personBId == this.personBId &&
          other.type == this.type &&
          other.confidence == this.confidence &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class PartnerRelationshipsCompanion
    extends UpdateCompanion<PartnerRelationship> {
  final Value<String> id;
  final Value<String> familyId;
  final Value<String> personAId;
  final Value<String> personBId;
  final Value<String> type;
  final Value<String> confidence;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const PartnerRelationshipsCompanion({
    this.id = const Value.absent(),
    this.familyId = const Value.absent(),
    this.personAId = const Value.absent(),
    this.personBId = const Value.absent(),
    this.type = const Value.absent(),
    this.confidence = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PartnerRelationshipsCompanion.insert({
    required String id,
    required String familyId,
    required String personAId,
    required String personBId,
    required String type,
    required String confidence,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       familyId = Value(familyId),
       personAId = Value(personAId),
       personBId = Value(personBId),
       type = Value(type),
       confidence = Value(confidence),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<PartnerRelationship> custom({
    Expression<String>? id,
    Expression<String>? familyId,
    Expression<String>? personAId,
    Expression<String>? personBId,
    Expression<String>? type,
    Expression<String>? confidence,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (familyId != null) 'family_id': familyId,
      if (personAId != null) 'person_a_id': personAId,
      if (personBId != null) 'person_b_id': personBId,
      if (type != null) 'type': type,
      if (confidence != null) 'confidence': confidence,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PartnerRelationshipsCompanion copyWith({
    Value<String>? id,
    Value<String>? familyId,
    Value<String>? personAId,
    Value<String>? personBId,
    Value<String>? type,
    Value<String>? confidence,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return PartnerRelationshipsCompanion(
      id: id ?? this.id,
      familyId: familyId ?? this.familyId,
      personAId: personAId ?? this.personAId,
      personBId: personBId ?? this.personBId,
      type: type ?? this.type,
      confidence: confidence ?? this.confidence,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (familyId.present) {
      map['family_id'] = Variable<String>(familyId.value);
    }
    if (personAId.present) {
      map['person_a_id'] = Variable<String>(personAId.value);
    }
    if (personBId.present) {
      map['person_b_id'] = Variable<String>(personBId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (confidence.present) {
      map['confidence'] = Variable<String>(confidence.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PartnerRelationshipsCompanion(')
          ..write('id: $id, ')
          ..write('familyId: $familyId, ')
          ..write('personAId: $personAId, ')
          ..write('personBId: $personBId, ')
          ..write('type: $type, ')
          ..write('confidence: $confidence, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RelationshipEventsTable extends RelationshipEvents
    with TableInfo<$RelationshipEventsTable, RelationshipEvent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RelationshipEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _relationshipIdMeta = const VerificationMeta(
    'relationshipId',
  );
  @override
  late final GeneratedColumn<String> relationshipId = GeneratedColumn<String>(
    'relationship_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateYearMeta = const VerificationMeta(
    'dateYear',
  );
  @override
  late final GeneratedColumn<String> dateYear = GeneratedColumn<String>(
    'date_year',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dateMonthMeta = const VerificationMeta(
    'dateMonth',
  );
  @override
  late final GeneratedColumn<String> dateMonth = GeneratedColumn<String>(
    'date_month',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dateDayMeta = const VerificationMeta(
    'dateDay',
  );
  @override
  late final GeneratedColumn<String> dateDay = GeneratedColumn<String>(
    'date_day',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _datePrecisionMeta = const VerificationMeta(
    'datePrecision',
  );
  @override
  late final GeneratedColumn<String> datePrecision = GeneratedColumn<String>(
    'date_precision',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dateQualifierMeta = const VerificationMeta(
    'dateQualifier',
  );
  @override
  late final GeneratedColumn<String> dateQualifier = GeneratedColumn<String>(
    'date_qualifier',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _confidenceMeta = const VerificationMeta(
    'confidence',
  );
  @override
  late final GeneratedColumn<String> confidence = GeneratedColumn<String>(
    'confidence',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    relationshipId,
    type,
    dateYear,
    dateMonth,
    dateDay,
    datePrecision,
    dateQualifier,
    confidence,
    notes,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'relationship_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<RelationshipEvent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('relationship_id')) {
      context.handle(
        _relationshipIdMeta,
        relationshipId.isAcceptableOrUnknown(
          data['relationship_id']!,
          _relationshipIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_relationshipIdMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('date_year')) {
      context.handle(
        _dateYearMeta,
        dateYear.isAcceptableOrUnknown(data['date_year']!, _dateYearMeta),
      );
    }
    if (data.containsKey('date_month')) {
      context.handle(
        _dateMonthMeta,
        dateMonth.isAcceptableOrUnknown(data['date_month']!, _dateMonthMeta),
      );
    }
    if (data.containsKey('date_day')) {
      context.handle(
        _dateDayMeta,
        dateDay.isAcceptableOrUnknown(data['date_day']!, _dateDayMeta),
      );
    }
    if (data.containsKey('date_precision')) {
      context.handle(
        _datePrecisionMeta,
        datePrecision.isAcceptableOrUnknown(
          data['date_precision']!,
          _datePrecisionMeta,
        ),
      );
    }
    if (data.containsKey('date_qualifier')) {
      context.handle(
        _dateQualifierMeta,
        dateQualifier.isAcceptableOrUnknown(
          data['date_qualifier']!,
          _dateQualifierMeta,
        ),
      );
    }
    if (data.containsKey('confidence')) {
      context.handle(
        _confidenceMeta,
        confidence.isAcceptableOrUnknown(data['confidence']!, _confidenceMeta),
      );
    } else if (isInserting) {
      context.missing(_confidenceMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RelationshipEvent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RelationshipEvent(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      relationshipId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}relationship_id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      dateYear: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date_year'],
      ),
      dateMonth: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date_month'],
      ),
      dateDay: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date_day'],
      ),
      datePrecision: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date_precision'],
      ),
      dateQualifier: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date_qualifier'],
      ),
      confidence: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}confidence'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $RelationshipEventsTable createAlias(String alias) {
    return $RelationshipEventsTable(attachedDatabase, alias);
  }
}

class RelationshipEvent extends DataClass
    implements Insertable<RelationshipEvent> {
  final String id;
  final String relationshipId;
  final String type;
  final String? dateYear;
  final String? dateMonth;
  final String? dateDay;
  final String? datePrecision;
  final String? dateQualifier;
  final String confidence;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;
  const RelationshipEvent({
    required this.id,
    required this.relationshipId,
    required this.type,
    this.dateYear,
    this.dateMonth,
    this.dateDay,
    this.datePrecision,
    this.dateQualifier,
    required this.confidence,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['relationship_id'] = Variable<String>(relationshipId);
    map['type'] = Variable<String>(type);
    if (!nullToAbsent || dateYear != null) {
      map['date_year'] = Variable<String>(dateYear);
    }
    if (!nullToAbsent || dateMonth != null) {
      map['date_month'] = Variable<String>(dateMonth);
    }
    if (!nullToAbsent || dateDay != null) {
      map['date_day'] = Variable<String>(dateDay);
    }
    if (!nullToAbsent || datePrecision != null) {
      map['date_precision'] = Variable<String>(datePrecision);
    }
    if (!nullToAbsent || dateQualifier != null) {
      map['date_qualifier'] = Variable<String>(dateQualifier);
    }
    map['confidence'] = Variable<String>(confidence);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  RelationshipEventsCompanion toCompanion(bool nullToAbsent) {
    return RelationshipEventsCompanion(
      id: Value(id),
      relationshipId: Value(relationshipId),
      type: Value(type),
      dateYear: dateYear == null && nullToAbsent
          ? const Value.absent()
          : Value(dateYear),
      dateMonth: dateMonth == null && nullToAbsent
          ? const Value.absent()
          : Value(dateMonth),
      dateDay: dateDay == null && nullToAbsent
          ? const Value.absent()
          : Value(dateDay),
      datePrecision: datePrecision == null && nullToAbsent
          ? const Value.absent()
          : Value(datePrecision),
      dateQualifier: dateQualifier == null && nullToAbsent
          ? const Value.absent()
          : Value(dateQualifier),
      confidence: Value(confidence),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory RelationshipEvent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RelationshipEvent(
      id: serializer.fromJson<String>(json['id']),
      relationshipId: serializer.fromJson<String>(json['relationshipId']),
      type: serializer.fromJson<String>(json['type']),
      dateYear: serializer.fromJson<String?>(json['dateYear']),
      dateMonth: serializer.fromJson<String?>(json['dateMonth']),
      dateDay: serializer.fromJson<String?>(json['dateDay']),
      datePrecision: serializer.fromJson<String?>(json['datePrecision']),
      dateQualifier: serializer.fromJson<String?>(json['dateQualifier']),
      confidence: serializer.fromJson<String>(json['confidence']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'relationshipId': serializer.toJson<String>(relationshipId),
      'type': serializer.toJson<String>(type),
      'dateYear': serializer.toJson<String?>(dateYear),
      'dateMonth': serializer.toJson<String?>(dateMonth),
      'dateDay': serializer.toJson<String?>(dateDay),
      'datePrecision': serializer.toJson<String?>(datePrecision),
      'dateQualifier': serializer.toJson<String?>(dateQualifier),
      'confidence': serializer.toJson<String>(confidence),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  RelationshipEvent copyWith({
    String? id,
    String? relationshipId,
    String? type,
    Value<String?> dateYear = const Value.absent(),
    Value<String?> dateMonth = const Value.absent(),
    Value<String?> dateDay = const Value.absent(),
    Value<String?> datePrecision = const Value.absent(),
    Value<String?> dateQualifier = const Value.absent(),
    String? confidence,
    Value<String?> notes = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => RelationshipEvent(
    id: id ?? this.id,
    relationshipId: relationshipId ?? this.relationshipId,
    type: type ?? this.type,
    dateYear: dateYear.present ? dateYear.value : this.dateYear,
    dateMonth: dateMonth.present ? dateMonth.value : this.dateMonth,
    dateDay: dateDay.present ? dateDay.value : this.dateDay,
    datePrecision: datePrecision.present
        ? datePrecision.value
        : this.datePrecision,
    dateQualifier: dateQualifier.present
        ? dateQualifier.value
        : this.dateQualifier,
    confidence: confidence ?? this.confidence,
    notes: notes.present ? notes.value : this.notes,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  RelationshipEvent copyWithCompanion(RelationshipEventsCompanion data) {
    return RelationshipEvent(
      id: data.id.present ? data.id.value : this.id,
      relationshipId: data.relationshipId.present
          ? data.relationshipId.value
          : this.relationshipId,
      type: data.type.present ? data.type.value : this.type,
      dateYear: data.dateYear.present ? data.dateYear.value : this.dateYear,
      dateMonth: data.dateMonth.present ? data.dateMonth.value : this.dateMonth,
      dateDay: data.dateDay.present ? data.dateDay.value : this.dateDay,
      datePrecision: data.datePrecision.present
          ? data.datePrecision.value
          : this.datePrecision,
      dateQualifier: data.dateQualifier.present
          ? data.dateQualifier.value
          : this.dateQualifier,
      confidence: data.confidence.present
          ? data.confidence.value
          : this.confidence,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RelationshipEvent(')
          ..write('id: $id, ')
          ..write('relationshipId: $relationshipId, ')
          ..write('type: $type, ')
          ..write('dateYear: $dateYear, ')
          ..write('dateMonth: $dateMonth, ')
          ..write('dateDay: $dateDay, ')
          ..write('datePrecision: $datePrecision, ')
          ..write('dateQualifier: $dateQualifier, ')
          ..write('confidence: $confidence, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    relationshipId,
    type,
    dateYear,
    dateMonth,
    dateDay,
    datePrecision,
    dateQualifier,
    confidence,
    notes,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RelationshipEvent &&
          other.id == this.id &&
          other.relationshipId == this.relationshipId &&
          other.type == this.type &&
          other.dateYear == this.dateYear &&
          other.dateMonth == this.dateMonth &&
          other.dateDay == this.dateDay &&
          other.datePrecision == this.datePrecision &&
          other.dateQualifier == this.dateQualifier &&
          other.confidence == this.confidence &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class RelationshipEventsCompanion extends UpdateCompanion<RelationshipEvent> {
  final Value<String> id;
  final Value<String> relationshipId;
  final Value<String> type;
  final Value<String?> dateYear;
  final Value<String?> dateMonth;
  final Value<String?> dateDay;
  final Value<String?> datePrecision;
  final Value<String?> dateQualifier;
  final Value<String> confidence;
  final Value<String?> notes;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const RelationshipEventsCompanion({
    this.id = const Value.absent(),
    this.relationshipId = const Value.absent(),
    this.type = const Value.absent(),
    this.dateYear = const Value.absent(),
    this.dateMonth = const Value.absent(),
    this.dateDay = const Value.absent(),
    this.datePrecision = const Value.absent(),
    this.dateQualifier = const Value.absent(),
    this.confidence = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RelationshipEventsCompanion.insert({
    required String id,
    required String relationshipId,
    required String type,
    this.dateYear = const Value.absent(),
    this.dateMonth = const Value.absent(),
    this.dateDay = const Value.absent(),
    this.datePrecision = const Value.absent(),
    this.dateQualifier = const Value.absent(),
    required String confidence,
    this.notes = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       relationshipId = Value(relationshipId),
       type = Value(type),
       confidence = Value(confidence),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<RelationshipEvent> custom({
    Expression<String>? id,
    Expression<String>? relationshipId,
    Expression<String>? type,
    Expression<String>? dateYear,
    Expression<String>? dateMonth,
    Expression<String>? dateDay,
    Expression<String>? datePrecision,
    Expression<String>? dateQualifier,
    Expression<String>? confidence,
    Expression<String>? notes,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (relationshipId != null) 'relationship_id': relationshipId,
      if (type != null) 'type': type,
      if (dateYear != null) 'date_year': dateYear,
      if (dateMonth != null) 'date_month': dateMonth,
      if (dateDay != null) 'date_day': dateDay,
      if (datePrecision != null) 'date_precision': datePrecision,
      if (dateQualifier != null) 'date_qualifier': dateQualifier,
      if (confidence != null) 'confidence': confidence,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RelationshipEventsCompanion copyWith({
    Value<String>? id,
    Value<String>? relationshipId,
    Value<String>? type,
    Value<String?>? dateYear,
    Value<String?>? dateMonth,
    Value<String?>? dateDay,
    Value<String?>? datePrecision,
    Value<String?>? dateQualifier,
    Value<String>? confidence,
    Value<String?>? notes,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return RelationshipEventsCompanion(
      id: id ?? this.id,
      relationshipId: relationshipId ?? this.relationshipId,
      type: type ?? this.type,
      dateYear: dateYear ?? this.dateYear,
      dateMonth: dateMonth ?? this.dateMonth,
      dateDay: dateDay ?? this.dateDay,
      datePrecision: datePrecision ?? this.datePrecision,
      dateQualifier: dateQualifier ?? this.dateQualifier,
      confidence: confidence ?? this.confidence,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (relationshipId.present) {
      map['relationship_id'] = Variable<String>(relationshipId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (dateYear.present) {
      map['date_year'] = Variable<String>(dateYear.value);
    }
    if (dateMonth.present) {
      map['date_month'] = Variable<String>(dateMonth.value);
    }
    if (dateDay.present) {
      map['date_day'] = Variable<String>(dateDay.value);
    }
    if (datePrecision.present) {
      map['date_precision'] = Variable<String>(datePrecision.value);
    }
    if (dateQualifier.present) {
      map['date_qualifier'] = Variable<String>(dateQualifier.value);
    }
    if (confidence.present) {
      map['confidence'] = Variable<String>(confidence.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RelationshipEventsCompanion(')
          ..write('id: $id, ')
          ..write('relationshipId: $relationshipId, ')
          ..write('type: $type, ')
          ..write('dateYear: $dateYear, ')
          ..write('dateMonth: $dateMonth, ')
          ..write('dateDay: $dateDay, ')
          ..write('datePrecision: $datePrecision, ')
          ..write('dateQualifier: $dateQualifier, ')
          ..write('confidence: $confidence, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PersonNicknamesTable extends PersonNicknames
    with TableInfo<$PersonNicknamesTable, PersonNickname> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PersonNicknamesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _personIdMeta = const VerificationMeta(
    'personId',
  );
  @override
  late final GeneratedColumn<String> personId = GeneratedColumn<String>(
    'person_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nicknameMeta = const VerificationMeta(
    'nickname',
  );
  @override
  late final GeneratedColumn<String> nickname = GeneratedColumn<String>(
    'nickname',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    personId,
    nickname,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'person_nicknames';
  @override
  VerificationContext validateIntegrity(
    Insertable<PersonNickname> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('person_id')) {
      context.handle(
        _personIdMeta,
        personId.isAcceptableOrUnknown(data['person_id']!, _personIdMeta),
      );
    } else if (isInserting) {
      context.missing(_personIdMeta);
    }
    if (data.containsKey('nickname')) {
      context.handle(
        _nicknameMeta,
        nickname.isAcceptableOrUnknown(data['nickname']!, _nicknameMeta),
      );
    } else if (isInserting) {
      context.missing(_nicknameMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PersonNickname map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PersonNickname(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      personId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}person_id'],
      )!,
      nickname: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nickname'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $PersonNicknamesTable createAlias(String alias) {
    return $PersonNicknamesTable(attachedDatabase, alias);
  }
}

class PersonNickname extends DataClass implements Insertable<PersonNickname> {
  final String id;
  final String personId;
  final String nickname;
  final DateTime createdAt;
  final DateTime updatedAt;
  const PersonNickname({
    required this.id,
    required this.personId,
    required this.nickname,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['person_id'] = Variable<String>(personId);
    map['nickname'] = Variable<String>(nickname);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  PersonNicknamesCompanion toCompanion(bool nullToAbsent) {
    return PersonNicknamesCompanion(
      id: Value(id),
      personId: Value(personId),
      nickname: Value(nickname),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory PersonNickname.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PersonNickname(
      id: serializer.fromJson<String>(json['id']),
      personId: serializer.fromJson<String>(json['personId']),
      nickname: serializer.fromJson<String>(json['nickname']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'personId': serializer.toJson<String>(personId),
      'nickname': serializer.toJson<String>(nickname),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  PersonNickname copyWith({
    String? id,
    String? personId,
    String? nickname,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => PersonNickname(
    id: id ?? this.id,
    personId: personId ?? this.personId,
    nickname: nickname ?? this.nickname,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  PersonNickname copyWithCompanion(PersonNicknamesCompanion data) {
    return PersonNickname(
      id: data.id.present ? data.id.value : this.id,
      personId: data.personId.present ? data.personId.value : this.personId,
      nickname: data.nickname.present ? data.nickname.value : this.nickname,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PersonNickname(')
          ..write('id: $id, ')
          ..write('personId: $personId, ')
          ..write('nickname: $nickname, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, personId, nickname, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PersonNickname &&
          other.id == this.id &&
          other.personId == this.personId &&
          other.nickname == this.nickname &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class PersonNicknamesCompanion extends UpdateCompanion<PersonNickname> {
  final Value<String> id;
  final Value<String> personId;
  final Value<String> nickname;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const PersonNicknamesCompanion({
    this.id = const Value.absent(),
    this.personId = const Value.absent(),
    this.nickname = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PersonNicknamesCompanion.insert({
    required String id,
    required String personId,
    required String nickname,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       personId = Value(personId),
       nickname = Value(nickname),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<PersonNickname> custom({
    Expression<String>? id,
    Expression<String>? personId,
    Expression<String>? nickname,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (personId != null) 'person_id': personId,
      if (nickname != null) 'nickname': nickname,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PersonNicknamesCompanion copyWith({
    Value<String>? id,
    Value<String>? personId,
    Value<String>? nickname,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return PersonNicknamesCompanion(
      id: id ?? this.id,
      personId: personId ?? this.personId,
      nickname: nickname ?? this.nickname,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (personId.present) {
      map['person_id'] = Variable<String>(personId.value);
    }
    if (nickname.present) {
      map['nickname'] = Variable<String>(nickname.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PersonNicknamesCompanion(')
          ..write('id: $id, ')
          ..write('personId: $personId, ')
          ..write('nickname: $nickname, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HistoryEntriesTable extends HistoryEntries
    with TableInfo<$HistoryEntriesTable, HistoryEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HistoryEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _familyIdMeta = const VerificationMeta(
    'familyId',
  );
  @override
  late final GeneratedColumn<String> familyId = GeneratedColumn<String>(
    'family_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actionMeta = const VerificationMeta('action');
  @override
  late final GeneratedColumn<String> action = GeneratedColumn<String>(
    'action',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityTypeMeta = const VerificationMeta(
    'entityType',
  );
  @override
  late final GeneratedColumn<String> entityType = GeneratedColumn<String>(
    'entity_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityIdMeta = const VerificationMeta(
    'entityId',
  );
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
    'entity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _personIdMeta = const VerificationMeta(
    'personId',
  );
  @override
  late final GeneratedColumn<String> personId = GeneratedColumn<String>(
    'person_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _relatedPersonIdMeta = const VerificationMeta(
    'relatedPersonId',
  );
  @override
  late final GeneratedColumn<String> relatedPersonId = GeneratedColumn<String>(
    'related_person_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    familyId,
    action,
    entityType,
    entityId,
    title,
    description,
    personId,
    relatedPersonId,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'history_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<HistoryEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('family_id')) {
      context.handle(
        _familyIdMeta,
        familyId.isAcceptableOrUnknown(data['family_id']!, _familyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_familyIdMeta);
    }
    if (data.containsKey('action')) {
      context.handle(
        _actionMeta,
        action.isAcceptableOrUnknown(data['action']!, _actionMeta),
      );
    } else if (isInserting) {
      context.missing(_actionMeta);
    }
    if (data.containsKey('entity_type')) {
      context.handle(
        _entityTypeMeta,
        entityType.isAcceptableOrUnknown(data['entity_type']!, _entityTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(
        _entityIdMeta,
        entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('person_id')) {
      context.handle(
        _personIdMeta,
        personId.isAcceptableOrUnknown(data['person_id']!, _personIdMeta),
      );
    }
    if (data.containsKey('related_person_id')) {
      context.handle(
        _relatedPersonIdMeta,
        relatedPersonId.isAcceptableOrUnknown(
          data['related_person_id']!,
          _relatedPersonIdMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HistoryEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HistoryEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      familyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}family_id'],
      )!,
      action: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}action'],
      )!,
      entityType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_type'],
      )!,
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      personId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}person_id'],
      ),
      relatedPersonId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}related_person_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $HistoryEntriesTable createAlias(String alias) {
    return $HistoryEntriesTable(attachedDatabase, alias);
  }
}

class HistoryEntry extends DataClass implements Insertable<HistoryEntry> {
  final String id;
  final String familyId;
  final String action;
  final String entityType;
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
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['family_id'] = Variable<String>(familyId);
    map['action'] = Variable<String>(action);
    map['entity_type'] = Variable<String>(entityType);
    map['entity_id'] = Variable<String>(entityId);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || personId != null) {
      map['person_id'] = Variable<String>(personId);
    }
    if (!nullToAbsent || relatedPersonId != null) {
      map['related_person_id'] = Variable<String>(relatedPersonId);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  HistoryEntriesCompanion toCompanion(bool nullToAbsent) {
    return HistoryEntriesCompanion(
      id: Value(id),
      familyId: Value(familyId),
      action: Value(action),
      entityType: Value(entityType),
      entityId: Value(entityId),
      title: Value(title),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      personId: personId == null && nullToAbsent
          ? const Value.absent()
          : Value(personId),
      relatedPersonId: relatedPersonId == null && nullToAbsent
          ? const Value.absent()
          : Value(relatedPersonId),
      createdAt: Value(createdAt),
    );
  }

  factory HistoryEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HistoryEntry(
      id: serializer.fromJson<String>(json['id']),
      familyId: serializer.fromJson<String>(json['familyId']),
      action: serializer.fromJson<String>(json['action']),
      entityType: serializer.fromJson<String>(json['entityType']),
      entityId: serializer.fromJson<String>(json['entityId']),
      title: serializer.fromJson<String>(json['title']),
      description: serializer.fromJson<String?>(json['description']),
      personId: serializer.fromJson<String?>(json['personId']),
      relatedPersonId: serializer.fromJson<String?>(json['relatedPersonId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'familyId': serializer.toJson<String>(familyId),
      'action': serializer.toJson<String>(action),
      'entityType': serializer.toJson<String>(entityType),
      'entityId': serializer.toJson<String>(entityId),
      'title': serializer.toJson<String>(title),
      'description': serializer.toJson<String?>(description),
      'personId': serializer.toJson<String?>(personId),
      'relatedPersonId': serializer.toJson<String?>(relatedPersonId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  HistoryEntry copyWith({
    String? id,
    String? familyId,
    String? action,
    String? entityType,
    String? entityId,
    String? title,
    Value<String?> description = const Value.absent(),
    Value<String?> personId = const Value.absent(),
    Value<String?> relatedPersonId = const Value.absent(),
    DateTime? createdAt,
  }) => HistoryEntry(
    id: id ?? this.id,
    familyId: familyId ?? this.familyId,
    action: action ?? this.action,
    entityType: entityType ?? this.entityType,
    entityId: entityId ?? this.entityId,
    title: title ?? this.title,
    description: description.present ? description.value : this.description,
    personId: personId.present ? personId.value : this.personId,
    relatedPersonId: relatedPersonId.present
        ? relatedPersonId.value
        : this.relatedPersonId,
    createdAt: createdAt ?? this.createdAt,
  );
  HistoryEntry copyWithCompanion(HistoryEntriesCompanion data) {
    return HistoryEntry(
      id: data.id.present ? data.id.value : this.id,
      familyId: data.familyId.present ? data.familyId.value : this.familyId,
      action: data.action.present ? data.action.value : this.action,
      entityType: data.entityType.present
          ? data.entityType.value
          : this.entityType,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      title: data.title.present ? data.title.value : this.title,
      description: data.description.present
          ? data.description.value
          : this.description,
      personId: data.personId.present ? data.personId.value : this.personId,
      relatedPersonId: data.relatedPersonId.present
          ? data.relatedPersonId.value
          : this.relatedPersonId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HistoryEntry(')
          ..write('id: $id, ')
          ..write('familyId: $familyId, ')
          ..write('action: $action, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('personId: $personId, ')
          ..write('relatedPersonId: $relatedPersonId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    familyId,
    action,
    entityType,
    entityId,
    title,
    description,
    personId,
    relatedPersonId,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HistoryEntry &&
          other.id == this.id &&
          other.familyId == this.familyId &&
          other.action == this.action &&
          other.entityType == this.entityType &&
          other.entityId == this.entityId &&
          other.title == this.title &&
          other.description == this.description &&
          other.personId == this.personId &&
          other.relatedPersonId == this.relatedPersonId &&
          other.createdAt == this.createdAt);
}

class HistoryEntriesCompanion extends UpdateCompanion<HistoryEntry> {
  final Value<String> id;
  final Value<String> familyId;
  final Value<String> action;
  final Value<String> entityType;
  final Value<String> entityId;
  final Value<String> title;
  final Value<String?> description;
  final Value<String?> personId;
  final Value<String?> relatedPersonId;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const HistoryEntriesCompanion({
    this.id = const Value.absent(),
    this.familyId = const Value.absent(),
    this.action = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityId = const Value.absent(),
    this.title = const Value.absent(),
    this.description = const Value.absent(),
    this.personId = const Value.absent(),
    this.relatedPersonId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HistoryEntriesCompanion.insert({
    required String id,
    required String familyId,
    required String action,
    required String entityType,
    required String entityId,
    required String title,
    this.description = const Value.absent(),
    this.personId = const Value.absent(),
    this.relatedPersonId = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       familyId = Value(familyId),
       action = Value(action),
       entityType = Value(entityType),
       entityId = Value(entityId),
       title = Value(title),
       createdAt = Value(createdAt);
  static Insertable<HistoryEntry> custom({
    Expression<String>? id,
    Expression<String>? familyId,
    Expression<String>? action,
    Expression<String>? entityType,
    Expression<String>? entityId,
    Expression<String>? title,
    Expression<String>? description,
    Expression<String>? personId,
    Expression<String>? relatedPersonId,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (familyId != null) 'family_id': familyId,
      if (action != null) 'action': action,
      if (entityType != null) 'entity_type': entityType,
      if (entityId != null) 'entity_id': entityId,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (personId != null) 'person_id': personId,
      if (relatedPersonId != null) 'related_person_id': relatedPersonId,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HistoryEntriesCompanion copyWith({
    Value<String>? id,
    Value<String>? familyId,
    Value<String>? action,
    Value<String>? entityType,
    Value<String>? entityId,
    Value<String>? title,
    Value<String?>? description,
    Value<String?>? personId,
    Value<String?>? relatedPersonId,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return HistoryEntriesCompanion(
      id: id ?? this.id,
      familyId: familyId ?? this.familyId,
      action: action ?? this.action,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      title: title ?? this.title,
      description: description ?? this.description,
      personId: personId ?? this.personId,
      relatedPersonId: relatedPersonId ?? this.relatedPersonId,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (familyId.present) {
      map['family_id'] = Variable<String>(familyId.value);
    }
    if (action.present) {
      map['action'] = Variable<String>(action.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (personId.present) {
      map['person_id'] = Variable<String>(personId.value);
    }
    if (relatedPersonId.present) {
      map['related_person_id'] = Variable<String>(relatedPersonId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HistoryEntriesCompanion(')
          ..write('id: $id, ')
          ..write('familyId: $familyId, ')
          ..write('action: $action, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('personId: $personId, ')
          ..write('relatedPersonId: $relatedPersonId, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $FamiliesTable families = $FamiliesTable(this);
  late final $PeopleTable people = $PeopleTable(this);
  late final $ParentRelationshipsTable parentRelationships =
      $ParentRelationshipsTable(this);
  late final $PartnerRelationshipsTable partnerRelationships =
      $PartnerRelationshipsTable(this);
  late final $RelationshipEventsTable relationshipEvents =
      $RelationshipEventsTable(this);
  late final $PersonNicknamesTable personNicknames = $PersonNicknamesTable(
    this,
  );
  late final $HistoryEntriesTable historyEntries = $HistoryEntriesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    families,
    people,
    parentRelationships,
    partnerRelationships,
    relationshipEvents,
    personNicknames,
    historyEntries,
  ];
}

typedef $$FamiliesTableCreateCompanionBuilder = FamiliesCompanion Function({
  required String id,
  Value<String?> name,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$FamiliesTableUpdateCompanionBuilder = FamiliesCompanion Function({
  Value<String> id,
  Value<String?> name,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

class $$FamiliesTableFilterComposer
    extends Composer<_$AppDatabase, $FamiliesTable> {
  $$FamiliesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FamiliesTableOrderingComposer
    extends Composer<_$AppDatabase, $FamiliesTable> {
  $$FamiliesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FamiliesTableAnnotationComposer
    extends Composer<_$AppDatabase, $FamiliesTable> {
  $$FamiliesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$FamiliesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FamiliesTable,
          Family,
          $$FamiliesTableFilterComposer,
          $$FamiliesTableOrderingComposer,
          $$FamiliesTableAnnotationComposer,
          $$FamiliesTableCreateCompanionBuilder,
          $$FamiliesTableUpdateCompanionBuilder,
          (Family, BaseReferences<_$AppDatabase, $FamiliesTable, Family>),
          Family,
          PrefetchHooks Function()
        > {
  $$FamiliesTableTableManager(_$AppDatabase db, $FamiliesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FamiliesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FamiliesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FamiliesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> name = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FamiliesCompanion(
                id: id,
                name: name,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> name = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FamiliesCompanion.insert(
                id: id,
                name: name,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FamiliesTable, Family>(table),
                  BaseReferences<_$AppDatabase, $FamiliesTable, Family>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FamiliesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FamiliesTable,
      Family,
      $$FamiliesTableFilterComposer,
      $$FamiliesTableOrderingComposer,
      $$FamiliesTableAnnotationComposer,
      $$FamiliesTableCreateCompanionBuilder,
      $$FamiliesTableUpdateCompanionBuilder,
      (Family, BaseReferences<_$AppDatabase, $FamiliesTable, Family>),
      Family,
      PrefetchHooks Function()
    >;
typedef $$PeopleTableCreateCompanionBuilder = PeopleCompanion Function({
  required String id,
  required String familyId,
  Value<String?> firstName,
  Value<String?> middleName,
  Value<String?> lastName,
  Value<String?> displayName,
  required String gender,
  Value<String?> birthYear,
  Value<String?> birthMonth,
  Value<String?> birthDay,
  required String birthPrecision,
  required String birthQualifier,
  Value<String?> deathYear,
  Value<String?> deathMonth,
  Value<String?> deathDay,
  required String deathPrecision,
  required String deathQualifier,
  Value<String?> birthPlace,
  Value<String?> deathPlace,
  Value<String?> biography,
  Value<String?> notes,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$PeopleTableUpdateCompanionBuilder = PeopleCompanion Function({
  Value<String> id,
  Value<String> familyId,
  Value<String?> firstName,
  Value<String?> middleName,
  Value<String?> lastName,
  Value<String?> displayName,
  Value<String> gender,
  Value<String?> birthYear,
  Value<String?> birthMonth,
  Value<String?> birthDay,
  Value<String> birthPrecision,
  Value<String> birthQualifier,
  Value<String?> deathYear,
  Value<String?> deathMonth,
  Value<String?> deathDay,
  Value<String> deathPrecision,
  Value<String> deathQualifier,
  Value<String?> birthPlace,
  Value<String?> deathPlace,
  Value<String?> biography,
  Value<String?> notes,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

class $$PeopleTableFilterComposer
    extends Composer<_$AppDatabase, $PeopleTable> {
  $$PeopleTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get familyId => $composableBuilder(
    column: $table.familyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get firstName => $composableBuilder(
    column: $table.firstName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get middleName => $composableBuilder(
    column: $table.middleName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastName => $composableBuilder(
    column: $table.lastName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gender => $composableBuilder(
    column: $table.gender,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get birthYear => $composableBuilder(
    column: $table.birthYear,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get birthMonth => $composableBuilder(
    column: $table.birthMonth,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get birthDay => $composableBuilder(
    column: $table.birthDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get birthPrecision => $composableBuilder(
    column: $table.birthPrecision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get birthQualifier => $composableBuilder(
    column: $table.birthQualifier,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deathYear => $composableBuilder(
    column: $table.deathYear,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deathMonth => $composableBuilder(
    column: $table.deathMonth,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deathDay => $composableBuilder(
    column: $table.deathDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deathPrecision => $composableBuilder(
    column: $table.deathPrecision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deathQualifier => $composableBuilder(
    column: $table.deathQualifier,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get birthPlace => $composableBuilder(
    column: $table.birthPlace,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deathPlace => $composableBuilder(
    column: $table.deathPlace,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get biography => $composableBuilder(
    column: $table.biography,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PeopleTableOrderingComposer
    extends Composer<_$AppDatabase, $PeopleTable> {
  $$PeopleTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get familyId => $composableBuilder(
    column: $table.familyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get firstName => $composableBuilder(
    column: $table.firstName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get middleName => $composableBuilder(
    column: $table.middleName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastName => $composableBuilder(
    column: $table.lastName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gender => $composableBuilder(
    column: $table.gender,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get birthYear => $composableBuilder(
    column: $table.birthYear,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get birthMonth => $composableBuilder(
    column: $table.birthMonth,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get birthDay => $composableBuilder(
    column: $table.birthDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get birthPrecision => $composableBuilder(
    column: $table.birthPrecision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get birthQualifier => $composableBuilder(
    column: $table.birthQualifier,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deathYear => $composableBuilder(
    column: $table.deathYear,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deathMonth => $composableBuilder(
    column: $table.deathMonth,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deathDay => $composableBuilder(
    column: $table.deathDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deathPrecision => $composableBuilder(
    column: $table.deathPrecision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deathQualifier => $composableBuilder(
    column: $table.deathQualifier,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get birthPlace => $composableBuilder(
    column: $table.birthPlace,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deathPlace => $composableBuilder(
    column: $table.deathPlace,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get biography => $composableBuilder(
    column: $table.biography,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PeopleTableAnnotationComposer
    extends Composer<_$AppDatabase, $PeopleTable> {
  $$PeopleTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get familyId =>
      $composableBuilder(column: $table.familyId, builder: (column) => column);

  GeneratedColumn<String> get firstName =>
      $composableBuilder(column: $table.firstName, builder: (column) => column);

  GeneratedColumn<String> get middleName => $composableBuilder(
    column: $table.middleName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastName =>
      $composableBuilder(column: $table.lastName, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get gender =>
      $composableBuilder(column: $table.gender, builder: (column) => column);

  GeneratedColumn<String> get birthYear =>
      $composableBuilder(column: $table.birthYear, builder: (column) => column);

  GeneratedColumn<String> get birthMonth => $composableBuilder(
    column: $table.birthMonth,
    builder: (column) => column,
  );

  GeneratedColumn<String> get birthDay =>
      $composableBuilder(column: $table.birthDay, builder: (column) => column);

  GeneratedColumn<String> get birthPrecision => $composableBuilder(
    column: $table.birthPrecision,
    builder: (column) => column,
  );

  GeneratedColumn<String> get birthQualifier => $composableBuilder(
    column: $table.birthQualifier,
    builder: (column) => column,
  );

  GeneratedColumn<String> get deathYear =>
      $composableBuilder(column: $table.deathYear, builder: (column) => column);

  GeneratedColumn<String> get deathMonth => $composableBuilder(
    column: $table.deathMonth,
    builder: (column) => column,
  );

  GeneratedColumn<String> get deathDay =>
      $composableBuilder(column: $table.deathDay, builder: (column) => column);

  GeneratedColumn<String> get deathPrecision => $composableBuilder(
    column: $table.deathPrecision,
    builder: (column) => column,
  );

  GeneratedColumn<String> get deathQualifier => $composableBuilder(
    column: $table.deathQualifier,
    builder: (column) => column,
  );

  GeneratedColumn<String> get birthPlace => $composableBuilder(
    column: $table.birthPlace,
    builder: (column) => column,
  );

  GeneratedColumn<String> get deathPlace => $composableBuilder(
    column: $table.deathPlace,
    builder: (column) => column,
  );

  GeneratedColumn<String> get biography =>
      $composableBuilder(column: $table.biography, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$PeopleTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PeopleTable,
          PeopleData,
          $$PeopleTableFilterComposer,
          $$PeopleTableOrderingComposer,
          $$PeopleTableAnnotationComposer,
          $$PeopleTableCreateCompanionBuilder,
          $$PeopleTableUpdateCompanionBuilder,
          (PeopleData, BaseReferences<_$AppDatabase, $PeopleTable, PeopleData>),
          PeopleData,
          PrefetchHooks Function()
        > {
  $$PeopleTableTableManager(_$AppDatabase db, $PeopleTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PeopleTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PeopleTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PeopleTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> familyId = const Value.absent(),
                Value<String?> firstName = const Value.absent(),
                Value<String?> middleName = const Value.absent(),
                Value<String?> lastName = const Value.absent(),
                Value<String?> displayName = const Value.absent(),
                Value<String> gender = const Value.absent(),
                Value<String?> birthYear = const Value.absent(),
                Value<String?> birthMonth = const Value.absent(),
                Value<String?> birthDay = const Value.absent(),
                Value<String> birthPrecision = const Value.absent(),
                Value<String> birthQualifier = const Value.absent(),
                Value<String?> deathYear = const Value.absent(),
                Value<String?> deathMonth = const Value.absent(),
                Value<String?> deathDay = const Value.absent(),
                Value<String> deathPrecision = const Value.absent(),
                Value<String> deathQualifier = const Value.absent(),
                Value<String?> birthPlace = const Value.absent(),
                Value<String?> deathPlace = const Value.absent(),
                Value<String?> biography = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PeopleCompanion(
                id: id,
                familyId: familyId,
                firstName: firstName,
                middleName: middleName,
                lastName: lastName,
                displayName: displayName,
                gender: gender,
                birthYear: birthYear,
                birthMonth: birthMonth,
                birthDay: birthDay,
                birthPrecision: birthPrecision,
                birthQualifier: birthQualifier,
                deathYear: deathYear,
                deathMonth: deathMonth,
                deathDay: deathDay,
                deathPrecision: deathPrecision,
                deathQualifier: deathQualifier,
                birthPlace: birthPlace,
                deathPlace: deathPlace,
                biography: biography,
                notes: notes,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String familyId,
                Value<String?> firstName = const Value.absent(),
                Value<String?> middleName = const Value.absent(),
                Value<String?> lastName = const Value.absent(),
                Value<String?> displayName = const Value.absent(),
                required String gender,
                Value<String?> birthYear = const Value.absent(),
                Value<String?> birthMonth = const Value.absent(),
                Value<String?> birthDay = const Value.absent(),
                required String birthPrecision,
                required String birthQualifier,
                Value<String?> deathYear = const Value.absent(),
                Value<String?> deathMonth = const Value.absent(),
                Value<String?> deathDay = const Value.absent(),
                required String deathPrecision,
                required String deathQualifier,
                Value<String?> birthPlace = const Value.absent(),
                Value<String?> deathPlace = const Value.absent(),
                Value<String?> biography = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PeopleCompanion.insert(
                id: id,
                familyId: familyId,
                firstName: firstName,
                middleName: middleName,
                lastName: lastName,
                displayName: displayName,
                gender: gender,
                birthYear: birthYear,
                birthMonth: birthMonth,
                birthDay: birthDay,
                birthPrecision: birthPrecision,
                birthQualifier: birthQualifier,
                deathYear: deathYear,
                deathMonth: deathMonth,
                deathDay: deathDay,
                deathPrecision: deathPrecision,
                deathQualifier: deathQualifier,
                birthPlace: birthPlace,
                deathPlace: deathPlace,
                biography: biography,
                notes: notes,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PeopleTable, PeopleData>(table),
                  BaseReferences<_$AppDatabase, $PeopleTable, PeopleData>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PeopleTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PeopleTable,
      PeopleData,
      $$PeopleTableFilterComposer,
      $$PeopleTableOrderingComposer,
      $$PeopleTableAnnotationComposer,
      $$PeopleTableCreateCompanionBuilder,
      $$PeopleTableUpdateCompanionBuilder,
      (PeopleData, BaseReferences<_$AppDatabase, $PeopleTable, PeopleData>),
      PeopleData,
      PrefetchHooks Function()
    >;
typedef $$ParentRelationshipsTableCreateCompanionBuilder =
    ParentRelationshipsCompanion Function({
      required String id,
      required String familyId,
      required String parentId,
      required String childId,
      required String type,
      required String role,
      required String confidence,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$ParentRelationshipsTableUpdateCompanionBuilder =
    ParentRelationshipsCompanion Function({
      Value<String> id,
      Value<String> familyId,
      Value<String> parentId,
      Value<String> childId,
      Value<String> type,
      Value<String> role,
      Value<String> confidence,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

class $$ParentRelationshipsTableFilterComposer
    extends Composer<_$AppDatabase, $ParentRelationshipsTable> {
  $$ParentRelationshipsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get familyId => $composableBuilder(
    column: $table.familyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get parentId => $composableBuilder(
    column: $table.parentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get childId => $composableBuilder(
    column: $table.childId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ParentRelationshipsTableOrderingComposer
    extends Composer<_$AppDatabase, $ParentRelationshipsTable> {
  $$ParentRelationshipsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get familyId => $composableBuilder(
    column: $table.familyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get parentId => $composableBuilder(
    column: $table.parentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get childId => $composableBuilder(
    column: $table.childId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ParentRelationshipsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ParentRelationshipsTable> {
  $$ParentRelationshipsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get familyId =>
      $composableBuilder(column: $table.familyId, builder: (column) => column);

  GeneratedColumn<String> get parentId =>
      $composableBuilder(column: $table.parentId, builder: (column) => column);

  GeneratedColumn<String> get childId =>
      $composableBuilder(column: $table.childId, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$ParentRelationshipsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ParentRelationshipsTable,
          ParentRelationship,
          $$ParentRelationshipsTableFilterComposer,
          $$ParentRelationshipsTableOrderingComposer,
          $$ParentRelationshipsTableAnnotationComposer,
          $$ParentRelationshipsTableCreateCompanionBuilder,
          $$ParentRelationshipsTableUpdateCompanionBuilder,
          (
            ParentRelationship,
            BaseReferences<
              _$AppDatabase,
              $ParentRelationshipsTable,
              ParentRelationship
            >,
          ),
          ParentRelationship,
          PrefetchHooks Function()
        > {
  $$ParentRelationshipsTableTableManager(
    _$AppDatabase db,
    $ParentRelationshipsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ParentRelationshipsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ParentRelationshipsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ParentRelationshipsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> familyId = const Value.absent(),
                Value<String> parentId = const Value.absent(),
                Value<String> childId = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<String> confidence = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ParentRelationshipsCompanion(
                id: id,
                familyId: familyId,
                parentId: parentId,
                childId: childId,
                type: type,
                role: role,
                confidence: confidence,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String familyId,
                required String parentId,
                required String childId,
                required String type,
                required String role,
                required String confidence,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ParentRelationshipsCompanion.insert(
                id: id,
                familyId: familyId,
                parentId: parentId,
                childId: childId,
                type: type,
                role: role,
                confidence: confidence,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ParentRelationshipsTable, ParentRelationship>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $ParentRelationshipsTable,
                    ParentRelationship
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ParentRelationshipsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ParentRelationshipsTable,
      ParentRelationship,
      $$ParentRelationshipsTableFilterComposer,
      $$ParentRelationshipsTableOrderingComposer,
      $$ParentRelationshipsTableAnnotationComposer,
      $$ParentRelationshipsTableCreateCompanionBuilder,
      $$ParentRelationshipsTableUpdateCompanionBuilder,
      (
        ParentRelationship,
        BaseReferences<
          _$AppDatabase,
          $ParentRelationshipsTable,
          ParentRelationship
        >,
      ),
      ParentRelationship,
      PrefetchHooks Function()
    >;
typedef $$PartnerRelationshipsTableCreateCompanionBuilder =
    PartnerRelationshipsCompanion Function({
      required String id,
      required String familyId,
      required String personAId,
      required String personBId,
      required String type,
      required String confidence,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$PartnerRelationshipsTableUpdateCompanionBuilder =
    PartnerRelationshipsCompanion Function({
      Value<String> id,
      Value<String> familyId,
      Value<String> personAId,
      Value<String> personBId,
      Value<String> type,
      Value<String> confidence,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

class $$PartnerRelationshipsTableFilterComposer
    extends Composer<_$AppDatabase, $PartnerRelationshipsTable> {
  $$PartnerRelationshipsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get familyId => $composableBuilder(
    column: $table.familyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get personAId => $composableBuilder(
    column: $table.personAId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get personBId => $composableBuilder(
    column: $table.personBId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PartnerRelationshipsTableOrderingComposer
    extends Composer<_$AppDatabase, $PartnerRelationshipsTable> {
  $$PartnerRelationshipsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get familyId => $composableBuilder(
    column: $table.familyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get personAId => $composableBuilder(
    column: $table.personAId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get personBId => $composableBuilder(
    column: $table.personBId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PartnerRelationshipsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PartnerRelationshipsTable> {
  $$PartnerRelationshipsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get familyId =>
      $composableBuilder(column: $table.familyId, builder: (column) => column);

  GeneratedColumn<String> get personAId =>
      $composableBuilder(column: $table.personAId, builder: (column) => column);

  GeneratedColumn<String> get personBId =>
      $composableBuilder(column: $table.personBId, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$PartnerRelationshipsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PartnerRelationshipsTable,
          PartnerRelationship,
          $$PartnerRelationshipsTableFilterComposer,
          $$PartnerRelationshipsTableOrderingComposer,
          $$PartnerRelationshipsTableAnnotationComposer,
          $$PartnerRelationshipsTableCreateCompanionBuilder,
          $$PartnerRelationshipsTableUpdateCompanionBuilder,
          (
            PartnerRelationship,
            BaseReferences<
              _$AppDatabase,
              $PartnerRelationshipsTable,
              PartnerRelationship
            >,
          ),
          PartnerRelationship,
          PrefetchHooks Function()
        > {
  $$PartnerRelationshipsTableTableManager(
    _$AppDatabase db,
    $PartnerRelationshipsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PartnerRelationshipsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PartnerRelationshipsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$PartnerRelationshipsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> familyId = const Value.absent(),
                Value<String> personAId = const Value.absent(),
                Value<String> personBId = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> confidence = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PartnerRelationshipsCompanion(
                id: id,
                familyId: familyId,
                personAId: personAId,
                personBId: personBId,
                type: type,
                confidence: confidence,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String familyId,
                required String personAId,
                required String personBId,
                required String type,
                required String confidence,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PartnerRelationshipsCompanion.insert(
                id: id,
                familyId: familyId,
                personAId: personAId,
                personBId: personBId,
                type: type,
                confidence: confidence,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PartnerRelationshipsTable, PartnerRelationship>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $PartnerRelationshipsTable,
                    PartnerRelationship
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PartnerRelationshipsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PartnerRelationshipsTable,
      PartnerRelationship,
      $$PartnerRelationshipsTableFilterComposer,
      $$PartnerRelationshipsTableOrderingComposer,
      $$PartnerRelationshipsTableAnnotationComposer,
      $$PartnerRelationshipsTableCreateCompanionBuilder,
      $$PartnerRelationshipsTableUpdateCompanionBuilder,
      (
        PartnerRelationship,
        BaseReferences<
          _$AppDatabase,
          $PartnerRelationshipsTable,
          PartnerRelationship
        >,
      ),
      PartnerRelationship,
      PrefetchHooks Function()
    >;
typedef $$RelationshipEventsTableCreateCompanionBuilder =
    RelationshipEventsCompanion Function({
      required String id,
      required String relationshipId,
      required String type,
      Value<String?> dateYear,
      Value<String?> dateMonth,
      Value<String?> dateDay,
      Value<String?> datePrecision,
      Value<String?> dateQualifier,
      required String confidence,
      Value<String?> notes,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$RelationshipEventsTableUpdateCompanionBuilder =
    RelationshipEventsCompanion Function({
      Value<String> id,
      Value<String> relationshipId,
      Value<String> type,
      Value<String?> dateYear,
      Value<String?> dateMonth,
      Value<String?> dateDay,
      Value<String?> datePrecision,
      Value<String?> dateQualifier,
      Value<String> confidence,
      Value<String?> notes,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$RelationshipEventsTableFilterComposer
    extends Composer<_$AppDatabase, $RelationshipEventsTable> {
  $$RelationshipEventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get relationshipId => $composableBuilder(
    column: $table.relationshipId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dateYear => $composableBuilder(
    column: $table.dateYear,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dateMonth => $composableBuilder(
    column: $table.dateMonth,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dateDay => $composableBuilder(
    column: $table.dateDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get datePrecision => $composableBuilder(
    column: $table.datePrecision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dateQualifier => $composableBuilder(
    column: $table.dateQualifier,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RelationshipEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $RelationshipEventsTable> {
  $$RelationshipEventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get relationshipId => $composableBuilder(
    column: $table.relationshipId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dateYear => $composableBuilder(
    column: $table.dateYear,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dateMonth => $composableBuilder(
    column: $table.dateMonth,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dateDay => $composableBuilder(
    column: $table.dateDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get datePrecision => $composableBuilder(
    column: $table.datePrecision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dateQualifier => $composableBuilder(
    column: $table.dateQualifier,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RelationshipEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RelationshipEventsTable> {
  $$RelationshipEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get relationshipId => $composableBuilder(
    column: $table.relationshipId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get dateYear =>
      $composableBuilder(column: $table.dateYear, builder: (column) => column);

  GeneratedColumn<String> get dateMonth =>
      $composableBuilder(column: $table.dateMonth, builder: (column) => column);

  GeneratedColumn<String> get dateDay =>
      $composableBuilder(column: $table.dateDay, builder: (column) => column);

  GeneratedColumn<String> get datePrecision => $composableBuilder(
    column: $table.datePrecision,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dateQualifier => $composableBuilder(
    column: $table.dateQualifier,
    builder: (column) => column,
  );

  GeneratedColumn<String> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$RelationshipEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RelationshipEventsTable,
          RelationshipEvent,
          $$RelationshipEventsTableFilterComposer,
          $$RelationshipEventsTableOrderingComposer,
          $$RelationshipEventsTableAnnotationComposer,
          $$RelationshipEventsTableCreateCompanionBuilder,
          $$RelationshipEventsTableUpdateCompanionBuilder,
          (
            RelationshipEvent,
            BaseReferences<
              _$AppDatabase,
              $RelationshipEventsTable,
              RelationshipEvent
            >,
          ),
          RelationshipEvent,
          PrefetchHooks Function()
        > {
  $$RelationshipEventsTableTableManager(
    _$AppDatabase db,
    $RelationshipEventsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RelationshipEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RelationshipEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RelationshipEventsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> relationshipId = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String?> dateYear = const Value.absent(),
                Value<String?> dateMonth = const Value.absent(),
                Value<String?> dateDay = const Value.absent(),
                Value<String?> datePrecision = const Value.absent(),
                Value<String?> dateQualifier = const Value.absent(),
                Value<String> confidence = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RelationshipEventsCompanion(
                id: id,
                relationshipId: relationshipId,
                type: type,
                dateYear: dateYear,
                dateMonth: dateMonth,
                dateDay: dateDay,
                datePrecision: datePrecision,
                dateQualifier: dateQualifier,
                confidence: confidence,
                notes: notes,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String relationshipId,
                required String type,
                Value<String?> dateYear = const Value.absent(),
                Value<String?> dateMonth = const Value.absent(),
                Value<String?> dateDay = const Value.absent(),
                Value<String?> datePrecision = const Value.absent(),
                Value<String?> dateQualifier = const Value.absent(),
                required String confidence,
                Value<String?> notes = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => RelationshipEventsCompanion.insert(
                id: id,
                relationshipId: relationshipId,
                type: type,
                dateYear: dateYear,
                dateMonth: dateMonth,
                dateDay: dateDay,
                datePrecision: datePrecision,
                dateQualifier: dateQualifier,
                confidence: confidence,
                notes: notes,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RelationshipEventsTable, RelationshipEvent>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $RelationshipEventsTable,
                    RelationshipEvent
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RelationshipEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RelationshipEventsTable,
      RelationshipEvent,
      $$RelationshipEventsTableFilterComposer,
      $$RelationshipEventsTableOrderingComposer,
      $$RelationshipEventsTableAnnotationComposer,
      $$RelationshipEventsTableCreateCompanionBuilder,
      $$RelationshipEventsTableUpdateCompanionBuilder,
      (
        RelationshipEvent,
        BaseReferences<
          _$AppDatabase,
          $RelationshipEventsTable,
          RelationshipEvent
        >,
      ),
      RelationshipEvent,
      PrefetchHooks Function()
    >;
typedef $$PersonNicknamesTableCreateCompanionBuilder =
    PersonNicknamesCompanion Function({
      required String id,
      required String personId,
      required String nickname,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$PersonNicknamesTableUpdateCompanionBuilder =
    PersonNicknamesCompanion Function({
      Value<String> id,
      Value<String> personId,
      Value<String> nickname,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$PersonNicknamesTableFilterComposer
    extends Composer<_$AppDatabase, $PersonNicknamesTable> {
  $$PersonNicknamesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get personId => $composableBuilder(
    column: $table.personId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nickname => $composableBuilder(
    column: $table.nickname,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PersonNicknamesTableOrderingComposer
    extends Composer<_$AppDatabase, $PersonNicknamesTable> {
  $$PersonNicknamesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get personId => $composableBuilder(
    column: $table.personId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nickname => $composableBuilder(
    column: $table.nickname,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PersonNicknamesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PersonNicknamesTable> {
  $$PersonNicknamesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get personId =>
      $composableBuilder(column: $table.personId, builder: (column) => column);

  GeneratedColumn<String> get nickname =>
      $composableBuilder(column: $table.nickname, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$PersonNicknamesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PersonNicknamesTable,
          PersonNickname,
          $$PersonNicknamesTableFilterComposer,
          $$PersonNicknamesTableOrderingComposer,
          $$PersonNicknamesTableAnnotationComposer,
          $$PersonNicknamesTableCreateCompanionBuilder,
          $$PersonNicknamesTableUpdateCompanionBuilder,
          (
            PersonNickname,
            BaseReferences<
              _$AppDatabase,
              $PersonNicknamesTable,
              PersonNickname
            >,
          ),
          PersonNickname,
          PrefetchHooks Function()
        > {
  $$PersonNicknamesTableTableManager(
    _$AppDatabase db,
    $PersonNicknamesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PersonNicknamesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PersonNicknamesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PersonNicknamesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> personId = const Value.absent(),
                Value<String> nickname = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PersonNicknamesCompanion(
                id: id,
                personId: personId,
                nickname: nickname,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String personId,
                required String nickname,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => PersonNicknamesCompanion.insert(
                id: id,
                personId: personId,
                nickname: nickname,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PersonNicknamesTable, PersonNickname>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PersonNicknamesTable,
                    PersonNickname
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PersonNicknamesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PersonNicknamesTable,
      PersonNickname,
      $$PersonNicknamesTableFilterComposer,
      $$PersonNicknamesTableOrderingComposer,
      $$PersonNicknamesTableAnnotationComposer,
      $$PersonNicknamesTableCreateCompanionBuilder,
      $$PersonNicknamesTableUpdateCompanionBuilder,
      (
        PersonNickname,
        BaseReferences<_$AppDatabase, $PersonNicknamesTable, PersonNickname>,
      ),
      PersonNickname,
      PrefetchHooks Function()
    >;
typedef $$HistoryEntriesTableCreateCompanionBuilder =
    HistoryEntriesCompanion Function({
      required String id,
      required String familyId,
      required String action,
      required String entityType,
      required String entityId,
      required String title,
      Value<String?> description,
      Value<String?> personId,
      Value<String?> relatedPersonId,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$HistoryEntriesTableUpdateCompanionBuilder =
    HistoryEntriesCompanion Function({
      Value<String> id,
      Value<String> familyId,
      Value<String> action,
      Value<String> entityType,
      Value<String> entityId,
      Value<String> title,
      Value<String?> description,
      Value<String?> personId,
      Value<String?> relatedPersonId,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$HistoryEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $HistoryEntriesTable> {
  $$HistoryEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get familyId => $composableBuilder(
    column: $table.familyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get personId => $composableBuilder(
    column: $table.personId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get relatedPersonId => $composableBuilder(
    column: $table.relatedPersonId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HistoryEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $HistoryEntriesTable> {
  $$HistoryEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get familyId => $composableBuilder(
    column: $table.familyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get personId => $composableBuilder(
    column: $table.personId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get relatedPersonId => $composableBuilder(
    column: $table.relatedPersonId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HistoryEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $HistoryEntriesTable> {
  $$HistoryEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get familyId =>
      $composableBuilder(column: $table.familyId, builder: (column) => column);

  GeneratedColumn<String> get action =>
      $composableBuilder(column: $table.action, builder: (column) => column);

  GeneratedColumn<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get personId =>
      $composableBuilder(column: $table.personId, builder: (column) => column);

  GeneratedColumn<String> get relatedPersonId => $composableBuilder(
    column: $table.relatedPersonId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$HistoryEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HistoryEntriesTable,
          HistoryEntry,
          $$HistoryEntriesTableFilterComposer,
          $$HistoryEntriesTableOrderingComposer,
          $$HistoryEntriesTableAnnotationComposer,
          $$HistoryEntriesTableCreateCompanionBuilder,
          $$HistoryEntriesTableUpdateCompanionBuilder,
          (
            HistoryEntry,
            BaseReferences<_$AppDatabase, $HistoryEntriesTable, HistoryEntry>,
          ),
          HistoryEntry,
          PrefetchHooks Function()
        > {
  $$HistoryEntriesTableTableManager(
    _$AppDatabase db,
    $HistoryEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HistoryEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HistoryEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HistoryEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> familyId = const Value.absent(),
                Value<String> action = const Value.absent(),
                Value<String> entityType = const Value.absent(),
                Value<String> entityId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> personId = const Value.absent(),
                Value<String?> relatedPersonId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HistoryEntriesCompanion(
                id: id,
                familyId: familyId,
                action: action,
                entityType: entityType,
                entityId: entityId,
                title: title,
                description: description,
                personId: personId,
                relatedPersonId: relatedPersonId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String familyId,
                required String action,
                required String entityType,
                required String entityId,
                required String title,
                Value<String?> description = const Value.absent(),
                Value<String?> personId = const Value.absent(),
                Value<String?> relatedPersonId = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => HistoryEntriesCompanion.insert(
                id: id,
                familyId: familyId,
                action: action,
                entityType: entityType,
                entityId: entityId,
                title: title,
                description: description,
                personId: personId,
                relatedPersonId: relatedPersonId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HistoryEntriesTable, HistoryEntry>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $HistoryEntriesTable,
                    HistoryEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HistoryEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HistoryEntriesTable,
      HistoryEntry,
      $$HistoryEntriesTableFilterComposer,
      $$HistoryEntriesTableOrderingComposer,
      $$HistoryEntriesTableAnnotationComposer,
      $$HistoryEntriesTableCreateCompanionBuilder,
      $$HistoryEntriesTableUpdateCompanionBuilder,
      (
        HistoryEntry,
        BaseReferences<_$AppDatabase, $HistoryEntriesTable, HistoryEntry>,
      ),
      HistoryEntry,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$FamiliesTableTableManager get families =>
      $$FamiliesTableTableManager(_db, _db.families);
  $$PeopleTableTableManager get people =>
      $$PeopleTableTableManager(_db, _db.people);
  $$ParentRelationshipsTableTableManager get parentRelationships =>
      $$ParentRelationshipsTableTableManager(_db, _db.parentRelationships);
  $$PartnerRelationshipsTableTableManager get partnerRelationships =>
      $$PartnerRelationshipsTableTableManager(_db, _db.partnerRelationships);
  $$RelationshipEventsTableTableManager get relationshipEvents =>
      $$RelationshipEventsTableTableManager(_db, _db.relationshipEvents);
  $$PersonNicknamesTableTableManager get personNicknames =>
      $$PersonNicknamesTableTableManager(_db, _db.personNicknames);
  $$HistoryEntriesTableTableManager get historyEntries =>
      $$HistoryEntriesTableTableManager(_db, _db.historyEntries);
}
