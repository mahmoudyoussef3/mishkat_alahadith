/// The span UmmahAPI's Umm al-Qura tables cover, and the day arithmetic the
/// calendar screens share.
abstract final class IslamicCalendarRange {
  static final DateTime firstGregorianDay = DateTime.utc(1937, 3, 14);
  static final DateTime lastGregorianDay = DateTime.utc(2077, 11, 16);

  static const int firstHijriYear = 1356;
  static const int lastHijriYear = 1500;

  /// The most upcoming new moons `/api/moon/phases` returns at once.
  static const int maxNewMoons = 24;

  /// Whether the calendar covers [date]'s day.
  static bool coversGregorian(DateTime date) {
    final day = calendarDay(date);
    return !day.isBefore(firstGregorianDay) && !day.isAfter(lastGregorianDay);
  }

  /// [date]'s day, or the nearest day the calendar covers.
  static DateTime clampGregorian(DateTime date) {
    final day = calendarDay(date);
    if (day.isBefore(firstGregorianDay)) return firstGregorianDay;
    if (day.isAfter(lastGregorianDay)) return lastGregorianDay;
    return day;
  }

  static bool coversHijriYear(int year) =>
      year >= firstHijriYear && year <= lastHijriYear;

  /// Whether [month] and [day] can name a Hijri day; whether that month
  /// really has a 30th only the calendar knows.
  static bool isHijriMonthDay(int month, int day) =>
      month >= 1 && month <= 12 && day >= 1 && day <= 30;

  /// [date]'s day at UTC midnight, so day counts ignore clock changes.
  static DateTime calendarDay(DateTime date) =>
      DateTime.utc(date.year, date.month, date.day);

  /// Whole days from [from]'s day to [to]'s day; negative when [to] is
  /// earlier.
  static int daysBetween(DateTime from, DateTime to) =>
      calendarDay(to).difference(calendarDay(from)).inDays;
}
