import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/collection_reminder.dart';

/// The notifications that suggest a curated collection at its time.
abstract class CollectionReminderRepo {
  /// Whether the listener wants them and the system lets the app post them.
  Future<ApiResult<bool>> isEnabled();

  /// Saves the listener's choice. Turning it on asks for the notification
  /// permission, and fails if it is refused.
  Future<ApiResult<void>> setEnabled(bool enabled);

  /// Replaces any pending reminders with [reminders], each repeating at its
  /// time.
  Future<ApiResult<void>> schedule(List<CollectionReminder> reminders);

  Future<ApiResult<void>> cancel();
}
