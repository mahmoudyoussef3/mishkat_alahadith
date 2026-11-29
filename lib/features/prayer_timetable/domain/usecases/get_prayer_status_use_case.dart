import '../entities/daily_prayer_times.dart';
import '../entities/prayer_slot.dart';
import '../entities/prayer_status.dart';

/// Which prayer's time it is at a moment and how long until the next.
///
/// Imsak is not counted. Once isha has passed the next prayer is
/// tomorrow's fajr: from [tomorrow] when it is known, otherwise estimated
/// as today's fajr a day later (a minute or two off at most).
class GetPrayerStatusUseCase {
  const GetPrayerStatusUseCase();

  PrayerStatus call(
    DailyPrayerTimes today,
    DateTime now, {
    DailyPrayerTimes? tomorrow,
  }) {
    PrayerSlot? current;
    PrayerTime? next;
    for (final slot in PrayerSlot.statusOrder) {
      final time = today.timeOf(slot);
      if (time == null) continue;
      if (time.at.isAfter(now)) {
        next ??= time;
      } else {
        current = slot;
      }
    }

    if (next != null) {
      return PrayerStatus(
        current: current,
        next: next.slot,
        nextAt: next.at,
        remaining: _remaining(next.at, now),
      );
    }

    final tomorrowFajr =
        tomorrow?.timeOf(PrayerSlot.fajr)?.at ??
        today.timeOf(PrayerSlot.fajr)?.at.add(const Duration(days: 1)) ??
        now;
    return PrayerStatus(
      current: current,
      next: PrayerSlot.fajr,
      nextAt: tomorrowFajr,
      remaining: _remaining(tomorrowFajr, now),
      nextIsTomorrow: true,
    );
  }

  /// Whole seconds, so a status ticking each second changes once a second.
  static Duration _remaining(DateTime at, DateTime now) {
    final seconds = (at.difference(now).inMilliseconds / 1000).ceil();
    return Duration(seconds: seconds < 0 ? 0 : seconds);
  }
}
