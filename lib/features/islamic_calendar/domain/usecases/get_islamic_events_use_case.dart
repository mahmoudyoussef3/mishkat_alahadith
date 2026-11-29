import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/calendar_range.dart';
import '../entities/hijri_date.dart';
import '../entities/islamic_event.dart';
import '../repos/islamic_calendar_repo.dart';

/// Every yearly event, with the next one placed in time: its Hijri year,
/// its Gregorian day and the days left until it.
///
/// When the next event's day cannot be converted it is still returned,
/// without a countdown.
class GetIslamicEventsUseCase {
  final IslamicCalendarRepo _repo;

  GetIslamicEventsUseCase(this._repo);

  Future<ApiResult<IslamicEventsOverview>> call() async {
    switch (await _repo.getIslamicEvents()) {
      case ApiFailure(:final failure):
        return ApiResult.failure(failure);
      case ApiSuccess(data: final calendar):
        return ApiResult.success(
          IslamicEventsOverview(
            today: calendar.today,
            events: calendar.events,
            note: calendar.note,
            upcoming: await _upcoming(calendar),
          ),
        );
    }
  }

  Future<UpcomingIslamicEvent?> _upcoming(
    IslamicEventsCalendar calendar,
  ) async {
    final next = calendar.next;
    if (next == null) return null;
    final today = calendar.today;
    final event = calendar.events.firstWhere(
      (event) => event.fallsOn(month: next.month, day: next.day),
      orElse:
          () => IslamicEvent(month: next.month, day: next.day, name: next.name),
    );
    final year = hijriYearOfNext(
      today: today.hijri,
      month: next.month,
      day: next.day,
    );
    final converted = await _repo.gregorianFromHijri(
      year: year,
      month: next.month,
      day: next.day,
    );
    final gregorian = switch (converted) {
      ApiSuccess(:final data) => data.gregorian,
      ApiFailure() => null,
    };
    return UpcomingIslamicEvent(
      event: event,
      hijriYear: year,
      gregorianDate: gregorian,
      daysRemaining:
          gregorian == null
              ? null
              : daysUntil(from: today.gregorian, to: gregorian),
    );
  }

  /// The Hijri year [month]/[day] next falls in from [today]: this year
  /// while it is still ahead (or is today), otherwise the next.
  static int hijriYearOfNext({
    required HijriDate today,
    required int month,
    required int day,
  }) {
    final isToday = today.month == month && today.day == day;
    return isToday || today.isBefore(month: month, day: day)
        ? today.year
        : today.year + 1;
  }

  /// Days from [from] to [to], never below zero.
  static int daysUntil({required DateTime from, required DateTime to}) {
    final days = IslamicCalendarRange.daysBetween(from, to);
    return days < 0 ? 0 : days;
  }
}
