import 'prayer_slot.dart';

/// The three ten-day parts Ramadan is divided into.
enum RamadanThird {
  /// The first ten days: mercy.
  mercy,

  /// The middle ten: forgiveness.
  forgiveness,

  /// The last ten (nine or ten): salvation from the Fire.
  salvation,
}

/// A Ramadan that begins in a Gregorian year; some years hold two.
class RamadanOccurrence {
  final int hijriYear;
  final DateTime start;

  const RamadanOccurrence({required this.hijriYear, required this.start});
}

/// One day of Ramadan with its fasting times.
class RamadanDay {
  final int day;
  final DateTime date;

  /// The server's Hijri date as it reads ("1 Ramadan 1448").
  final String hijriDate;
  final RamadanThird third;
  final PrayerClock suhoorEnds;
  final PrayerClock fajr;
  final PrayerClock sunrise;
  final PrayerClock dhuhr;
  final PrayerClock asr;
  final PrayerClock iftar;
  final PrayerClock maghrib;
  final PrayerClock isha;

  const RamadanDay({
    required this.day,
    required this.date,
    required this.hijriDate,
    required this.third,
    required this.suhoorEnds,
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.iftar,
    required this.maghrib,
    required this.isha,
  });
}

/// Suhoor and iftar for every day of one Ramadan.
class RamadanTimetable {
  /// The Gregorian year asked for.
  final int year;
  final int hijriYear;
  final List<RamadanOccurrence> ramadansInYear;
  final DateTime start;
  final DateTime end;
  final List<RamadanDay> days;

  const RamadanTimetable({
    required this.year,
    required this.hijriYear,
    required this.ramadansInYear,
    required this.start,
    required this.end,
    required this.days,
  });

  int get dayCount => days.length;

  /// The days of each third, in order; a third with no days is left out.
  Map<RamadanThird, List<RamadanDay>> get daysByThird => {
    for (final third in RamadanThird.values)
      if (days.any((day) => day.third == third))
        third: [
          for (final day in days)
            if (day.third == third) day,
        ],
  };

  /// The day of Ramadan [date] falls on, or null outside it.
  RamadanDay? dayOn(DateTime date) {
    for (final day in days) {
      if (_sameDay(day.date, date)) return day;
    }
    return null;
  }

  /// Whole days from [today] to the first day; zero or less once begun.
  int daysUntilStart(DateTime today) => DateTime.utc(
    start.year,
    start.month,
    start.day,
  ).difference(DateTime.utc(today.year, today.month, today.day)).inDays;

  /// Whether the last day is before [today].
  bool hasEndedBy(DateTime today) =>
      DateTime(end.year, end.month, end.day)
          .isBefore(DateTime(today.year, today.month, today.day));

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
