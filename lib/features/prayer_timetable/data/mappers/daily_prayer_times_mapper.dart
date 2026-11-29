import '../../domain/entities/daily_prayer_times.dart';
import '../../domain/entities/prayer_slot.dart';
import '../models/daily_prayer_times_model.dart';
import 'timetable_parsing.dart';

extension DailyPrayerTimesModelMapper on DailyPrayerTimesModel {
  /// Fajr to isha are required; imsak is left out when missing.
  DailyPrayerTimes toEntity() {
    final times = <PrayerTime>[];
    for (final slot in PrayerSlot.values) {
      final clock = PrayerClock.tryParse(prayerTimes[slot.name]);
      final at = DateTime.tryParse(prayerDatetimes[slot.name] ?? '');
      if (clock == null || at == null) {
        if (slot == PrayerSlot.imsak) continue;
        throw FormatException('Missing or unreadable "${slot.name}"');
      }
      times.add(PrayerTime(slot: slot, clock: clock, at: at));
    }
    return DailyPrayerTimes(
      date: TimetableParsing.date(date),
      timezone: timezone,
      city: city?.toEntity(),
      method: calculationMethod,
      madhab: madhab,
      highLatitudeRule: highLatitudeRule,
      times: times,
    );
  }
}

extension NearestCityModelMapper on NearestCityModel {
  NearestCity toEntity() => NearestCity(
    name: name,
    countryCode: countryCode,
    distanceKm: distanceKm,
  );
}
