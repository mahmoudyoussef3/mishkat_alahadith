import 'prayer_slot.dart';

/// One time of the day: the clock the timetable prints and the instant it
/// falls at, for counting down to it.
class PrayerTime {
  final PrayerSlot slot;
  final PrayerClock clock;
  final DateTime at;

  const PrayerTime({required this.slot, required this.clock, required this.at});
}

/// The town UmmahAPI placed the coordinates in, when one is within 25 km.
class NearestCity {
  final String name;
  final String? countryCode;
  final double? distanceKm;

  const NearestCity({required this.name, this.countryCode, this.distanceKm});
}

/// A day's prayer times at a location, as the server calculated them.
class DailyPrayerTimes {
  /// The location's calendar day.
  final DateTime date;
  final String timezone;
  final NearestCity? city;
  final String method;
  final String madhab;
  final String highLatitudeRule;

  /// In the order of [PrayerSlot]; imsak may be missing.
  final List<PrayerTime> times;

  const DailyPrayerTimes({
    required this.date,
    required this.timezone,
    required this.method,
    required this.madhab,
    required this.highLatitudeRule,
    required this.times,
    this.city,
  });

  PrayerTime? timeOf(PrayerSlot slot) {
    for (final time in times) {
      if (time.slot == slot) return time;
    }
    return null;
  }
}
