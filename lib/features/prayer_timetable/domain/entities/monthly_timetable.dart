import 'prayer_slot.dart';

/// One row of a monthly timetable.
class TimetableDay {
  final DateTime date;
  final Map<PrayerSlot, PrayerClock> times;

  const TimetableDay({required this.date, required this.times});

  PrayerClock? operator [](PrayerSlot slot) => times[slot];
}

/// Every day of a Gregorian month.
class MonthlyTimetable {
  final int year;
  final int month;
  final String timezone;
  final List<TimetableDay> days;

  const MonthlyTimetable({
    required this.year,
    required this.month,
    required this.timezone,
    required this.days,
  });

  /// The row of [date], or null when it is not in this month.
  int? indexOf(DateTime date) {
    for (var i = 0; i < days.length; i++) {
      final day = days[i].date;
      if (day.year == date.year &&
          day.month == date.month &&
          day.day == date.day) {
        return i;
      }
    }
    return null;
  }
}
