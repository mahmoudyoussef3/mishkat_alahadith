part of 'prayer_timetable_home_cubit.dart';

@immutable
sealed class PrayerTimetableHomeState {
  const PrayerTimetableHomeState();
}

final class PrayerTimetableHomeLoading extends PrayerTimetableHomeState {
  const PrayerTimetableHomeLoading();
}

final class PrayerTimetableHomeFailure extends PrayerTimetableHomeState {
  final String message;

  const PrayerTimetableHomeFailure(this.message);
}

final class PrayerTimetableHomeLoaded extends PrayerTimetableHomeState {
  final TimetableContext context;

  /// The device's calendar day the timetable was asked for.
  final DateTime date;
  final DailyPrayerTimes today;

  /// Tomorrow's times, fetched once isha has passed, for the countdown to
  /// fajr; null until then or when they could not be had.
  final DailyPrayerTimes? tomorrow;

  /// Recomputed every second.
  final PrayerStatus status;

  const PrayerTimetableHomeLoaded({
    required this.context,
    required this.date,
    required this.today,
    required this.status,
    this.tomorrow,
  });

  PrayerTimetableHomeLoaded withStatus(PrayerStatus status) =>
      PrayerTimetableHomeLoaded(
        context: context,
        date: date,
        today: today,
        tomorrow: tomorrow,
        status: status,
      );

  PrayerTimetableHomeLoaded withTomorrow(
    DailyPrayerTimes tomorrow,
    PrayerStatus status,
  ) => PrayerTimetableHomeLoaded(
    context: context,
    date: date,
    today: today,
    tomorrow: tomorrow,
    status: status,
  );

  /// The clock of the next prayer; tomorrow's fajr once isha has passed.
  PrayerClock? get nextClock => status.nextIsTomorrow
      ? (tomorrow ?? today).timeOf(PrayerSlot.fajr)?.clock
      : today.timeOf(status.next)?.clock;

  /// Whether [other] shows the same timetable, whatever its countdown.
  bool showsSameDayAs(PrayerTimetableHomeLoaded other) =>
      identical(today, other.today) && context == other.context;
}
