class ValidationError {
  final String code;
  final String message;

  const ValidationError({
    required this.code,
    required this.message,
  });

  @override
  String toString() => '$code: $message';
}

class ValidationResult {
  final List<ValidationError> errors;
  final List<ValidationError> warnings;

  const ValidationResult({
    this.errors = const [],
    this.warnings = const [],
  });

  bool get isValid => errors.isEmpty;
  bool get hasWarnings => warnings.isNotEmpty;

  static const valid = ValidationResult();

  ValidationResult merge(ValidationResult other) {
    return ValidationResult(
      errors: [...errors, ...other.errors],
      warnings: [...warnings, ...other.warnings],
    );
  }
}