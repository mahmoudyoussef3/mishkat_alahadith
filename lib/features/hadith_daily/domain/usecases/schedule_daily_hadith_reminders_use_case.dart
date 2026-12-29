import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/daily_hadith.dart';
import '../repos/daily_hadith_notification_repo.dart';
import '../repos/daily_hadith_repo.dart';

/// Schedules a "حديث اليوم" notification for each planned day still ahead
/// when the reader wants them, and clears them when not.
class ScheduleDailyHadithRemindersUseCase {
  /// The hour, local time, the day's notification goes out. An hour after
  /// "آية اليوم", so the two do not arrive together.
  static const int reminderHour = 9;

  final DailyHadithRepo _days;
  final DailyHadithNotificationRepo _notifications;
  final DateTime Function() _now;

  ScheduleDailyHadithRemindersUseCase(
    this._days,
    this._notifications, {
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  /// The last call, which the next one waits for.
  Future<void> _previous = Future<void>.value();

  /// One call at a time, in order: a sync that read the choice as on must
  /// not schedule after the reader turned it off and it was cleared.
  Future<ApiResult<void>> call() {
    final result = _previous.then((_) => _apply());
    _previous = result;
    return result;
  }

  Future<ApiResult<void>> _apply() async {
    switch (await _notifications.isEnabled()) {
      case ApiFailure(:final failure):
        return ApiResult.failure(failure);
      case ApiSuccess(data: false):
        return _notifications.cancelReminders();
      case ApiSuccess(data: true):
        return switch (await _days.getPlannedDays()) {
          ApiFailure(:final failure) => ApiResult.failure(failure),
          ApiSuccess(:final data) => _notifications.scheduleReminders(
            remindersFor(data, now: _now()),
          ),
        };
    }
  }

  /// A notification at [reminderHour] on each of [days], leaving out those
  /// already past at [now].
  static List<DailyHadithReminder> remindersFor(
    List<DailyHadith> days, {
    required DateTime now,
  }) => [
    for (final dailyHadith in days)
      if (DateTime(
            dailyHadith.day.year,
            dailyHadith.day.month,
            dailyHadith.day.day,
            reminderHour,
          )
          case final fireAt when fireAt.isAfter(now))
        (fireAt: fireAt, dailyHadith: dailyHadith),
  ];
}
