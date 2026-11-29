import 'hijri_date.dart';

/// One day in both calendars, from the Umm al-Qura conversion endpoints.
class DateConversion {
  /// The Gregorian day at UTC midnight.
  final DateTime gregorian;
  final HijriDate hijri;

  const DateConversion({required this.gregorian, required this.hijri});

  @override
  bool operator ==(Object other) =>
      other is DateConversion &&
      other.gregorian == gregorian &&
      other.hijri == hijri;

  @override
  int get hashCode => Object.hash(gregorian, hijri);
}

/// The same conversion from the moon service, which also tells whether the
/// month is sacred and what it is known for.
class AstronomicalConversion {
  /// The Gregorian day at UTC midnight.
  final DateTime gregorian;
  final HijriDate hijri;
  final bool isSacredMonth;

  /// What the month is known for, in English; null when nothing is noted.
  final String? monthNote;

  /// The service's caveat about local sighting, in English.
  final String? note;

  const AstronomicalConversion({
    required this.gregorian,
    required this.hijri,
    this.isSacredMonth = false,
    this.monthNote,
    this.note,
  });
}

/// A conversion with its astronomical cross-check; the cross-check is null
/// when it could not be had.
class ConversionResult {
  final DateConversion calendar;
  final AstronomicalConversion? astronomical;

  const ConversionResult({required this.calendar, this.astronomical});
}
