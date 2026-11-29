/// A day of the Umm al-Qura (Hijri) calendar.
class HijriDate {
  final int year;
  final int month;
  final int day;

  /// The month as UmmahAPI spells it in English ("Jumada al-thani").
  final String monthName;

  /// The month in Arabic, with diacritics; empty when the answer had none.
  final String monthNameArabic;

  /// 29 or 30; null when the answer did not say.
  final int? daysInMonth;

  /// UmmahAPI's English rendering ("18 Jumada al-thani 1448 AH"); may be
  /// empty.
  final String formatted;

  const HijriDate({
    required this.year,
    required this.month,
    required this.day,
    this.monthName = '',
    this.monthNameArabic = '',
    this.daysInMonth,
    this.formatted = '',
  });

  /// Whether [month]/[day] of this date's year is still ahead of it.
  bool isBefore({required int month, required int day}) =>
      this.month < month || (this.month == month && this.day < day);

  @override
  bool operator ==(Object other) =>
      other is HijriDate &&
      other.year == year &&
      other.month == month &&
      other.day == day &&
      other.monthName == monthName &&
      other.monthNameArabic == monthNameArabic &&
      other.daysInMonth == daysInMonth &&
      other.formatted == formatted;

  @override
  int get hashCode => Object.hash(
    year,
    month,
    day,
    monthName,
    monthNameArabic,
    daysInMonth,
    formatted,
  );

  @override
  String toString() => 'HijriDate($year-$month-$day)';
}
