import '../../core/result/validation_result.dart';
import '../entities/person.dart';
import '../value_objects/family_date.dart';

class PersonValidator {
  const PersonValidator();

  ValidationResult validate(Person person) {
    final errors = <ValidationError>[];
    final warnings = <ValidationError>[];

    // Family reference is mandatory.
    if (person.familyId.trim().isEmpty) {
      errors.add(
        const ValidationError(
          code: 'family_id_required',
          message: 'A person must belong to a family.',
        ),
      );
    }

    // A person is allowed to have no name.
    //
    // This represents an unknown-person placeholder. Whether the person
    // is unknown is derived from the Person entity rather than validated
    // as an independent field.
    //
    // Therefore, no name-required validation is performed here.

    // Validate the internal consistency of the dates.
    _validateDate(person.birthDate, field: 'birth', errors: errors);

    _validateDate(person.deathDate, field: 'death', errors: errors);

    // A death date cannot be earlier than a birth date when both
    // dates are sufficiently precise and directly comparable.
    if (person.birthDate != null &&
        person.deathDate != null &&
        _isDefinitelyAfter(person.birthDate!, person.deathDate!)) {
      errors.add(
        const ValidationError(
          code: 'death_before_birth',
          message: 'Death date cannot be before birth date.',
        ),
      );
    }

    // A death date without a birth date is valid, but worth surfacing
    // to the user as a warning.
    if (person.birthDate == null && person.deathDate != null) {
      warnings.add(
        const ValidationError(
          code: 'death_without_birth',
          message: 'A death date is recorded without a known birth date.',
        ),
      );
    }

    return ValidationResult(errors: errors, warnings: warnings);
  }

  void _validateDate(
    FamilyDate? date, {
    required String field,
    required List<ValidationError> errors,
  }) {
    if (date == null) {
      return;
    }

    if (date.qualifier.name == 'unknown') {
      return;
    }

    if (date.year == null && date.month == null && date.day == null) {
      errors.add(
        ValidationError(
          code: '${field}_date_empty',
          message:
              'The $field date is marked as known but contains no date components.',
        ),
      );

      return;
    }

    if (date.month != null && (date.month! < 1 || date.month! > 12)) {
      errors.add(
        ValidationError(
          code: '${field}_date_invalid_month',
          message: 'The $field date contains an invalid month.',
        ),
      );
    }

    if (date.day != null && (date.day! < 1 || date.day! > 31)) {
      errors.add(
        ValidationError(
          code: '${field}_date_invalid_day',
          message: 'The $field date contains an invalid day.',
        ),
      );
    }
  }

  bool _isDefinitelyAfter(FamilyDate first, FamilyDate second) {
    // Qualifiers such as "before", "after", and "approximate"
    // make a strict comparison unsafe.
    if (first.qualifier.name != 'exact' || second.qualifier.name != 'exact') {
      return false;
    }

    // Compare only when both dates contain enough information.
    //
    // A year-only comparison is safe when the years differ.
    if (first.year != null && second.year != null) {
      if (first.year! > second.year!) {
        return true;
      }

      if (first.year! < second.year!) {
        return false;
      }
    }

    // Same year: compare month when both are known.
    if (first.month != null && second.month != null) {
      if (first.month! > second.month!) {
        return true;
      }

      if (first.month! < second.month!) {
        return false;
      }
    }

    // Same month: compare day when both are known.
    if (first.day != null && second.day != null) {
      return first.day! > second.day!;
    }

    return false;
  }
}
