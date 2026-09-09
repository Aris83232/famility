import '../enums/date_precision.dart';
import '../enums/date_qualifier.dart';

class FamilyDate {
  final int? year;
  final int? month;
  final int? day;
  final DatePrecision precision;
  final DateQualifier qualifier;

  const FamilyDate({
    this.year,
    this.month,
    this.day,
    this.precision = DatePrecision.year,
    this.qualifier = DateQualifier.exact,
  })  : assert(
          qualifier == DateQualifier.unknown ||
              year != null ||
              month != null ||
              day != null,
          'A known date must contain at least one date component.',
        ),
        assert(
          month == null || (month >= 1 && month <= 12),
          'Month must be between 1 and 12.',
        ),
        assert(
          day == null || (day >= 1 && day <= 31),
          'Day must be between 1 and 31.',
        );

  const FamilyDate.unknown()
      : year = null,
        month = null,
        day = null,
        precision = DatePrecision.year,
        qualifier = DateQualifier.unknown;

  const FamilyDate.year(
    int value, {
    this.qualifier = DateQualifier.exact,
  })  : year = value,
        month = null,
        day = null,
        precision = DatePrecision.year;

  const FamilyDate.month(
    int yearValue,
    int monthValue, {
    this.qualifier = DateQualifier.exact,
  })  : year = yearValue,
        month = monthValue,
        day = null,
        precision = DatePrecision.month;

  const FamilyDate.day(
    int yearValue,
    int monthValue,
    int dayValue, {
    this.qualifier = DateQualifier.exact,
  })  : year = yearValue,
        month = monthValue,
        day = dayValue,
        precision = DatePrecision.day;

  @override
  bool operator ==(Object other) {
    return other is FamilyDate &&
        other.year == year &&
        other.month == month &&
        other.day == day &&
        other.precision == precision &&
        other.qualifier == qualifier;
  }

  @override
  int get hashCode => Object.hash(
        year,
        month,
        day,
        precision,
        qualifier,
      );

  @override
  String toString() {
    if (qualifier == DateQualifier.unknown) {
      return 'Unknown';
    }

    final components = [
      if (year != null) year,
      if (month != null) month,
      if (day != null) day,
    ].join('-');

    return switch (qualifier) {
      DateQualifier.exact => components,
      DateQualifier.approximate => '~$components',
      DateQualifier.before => '<$components',
      DateQualifier.after => '>$components',
      DateQualifier.unknown => 'Unknown',
    };
  }
}