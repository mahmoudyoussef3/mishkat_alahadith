import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/daily_hadith.dart';

/// Whether the day's hadith reaches the reader as a notification, and the
/// notifications themselves, scheduled on the device one per day.
abstract class DailyHadithNotificationRepo {
  /// Whether the reader wants it and the system lets the app post it.
  Future<ApiResult<bool>> isEnabled();

  /// Saves the reader's choice. Turning it on asks for the notification
  /// permission, and fails if it is refused.
  Future<ApiResult<void>> setEnabled(bool enabled);

  /// Replaces every pending daily hadith notification with [reminders].
  Future<ApiResult<void>> scheduleReminders(
    List<DailyHadithReminder> reminders,
  );

  Future<ApiResult<void>> cancelReminders();
}
