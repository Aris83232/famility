import '../enums/gender.dart';
import '../value_objects/family_date.dart';

class Person {
  final String id;
  final String familyId;

  final String? firstName;
  final String? middleName;
  final String? lastName;
  final String? displayName;

  final Gender gender;

  final FamilyDate? birthDate;
  final FamilyDate? deathDate;

  final String? birthPlace;
  final String? deathPlace;

  final String? biography;
  final String? notes;

  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  const Person({
    required this.id,
    required this.familyId,
    this.firstName,
    this.middleName,
    this.lastName,
    this.displayName,
    this.gender = Gender.unknown,
    this.birthDate,
    this.deathDate,
    this.birthPlace,
    this.deathPlace,
    this.biography,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  bool get isDeleted => deletedAt != null;

  bool get isUnknownPerson {
    return firstName == null &&
        middleName == null &&
        lastName == null &&
        displayName == null;
  }

  String get name {
    if (displayName != null && displayName!.trim().isNotEmpty) {
      return displayName!;
    }

    final parts = [
      firstName,
      middleName,
      lastName,
    ].whereType<String>().where((value) => value.trim().isNotEmpty);

    final result = parts.join(' ');

    return result.isEmpty ? 'Unknown person' : result;
  }

  Person copyWith({
    String? firstName,
    String? middleName,
    String? lastName,
    String? displayName,
    Gender? gender,
    FamilyDate? birthDate,
    FamilyDate? deathDate,
    String? birthPlace,
    String? deathPlace,
    String? biography,
    String? notes,
    DateTime? updatedAt,
    DateTime? deletedAt,
  }) {
    return Person(
      id: id,
      familyId: familyId,
      firstName: firstName ?? this.firstName,
      middleName: middleName ?? this.middleName,
      lastName: lastName ?? this.lastName,
      displayName: displayName ?? this.displayName,
      gender: gender ?? this.gender,
      birthDate: birthDate ?? this.birthDate,
      deathDate: deathDate ?? this.deathDate,
      birthPlace: birthPlace ?? this.birthPlace,
      deathPlace: deathPlace ?? this.deathPlace,
      biography: biography ?? this.biography,
      notes: notes ?? this.notes,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is Person && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
