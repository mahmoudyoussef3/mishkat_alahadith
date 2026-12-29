import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../repos/daily_hadith_notification_repo.dart';
import 'schedule_daily_hadith_reminders_use_case.dart';

/// Turns the "حديث اليوم" notification on, scheduling the planned days at
/// once, or off, clearing those already scheduled.
class SetDailyHadithNotificationEnabledUseCase {
  final DailyHadithNotificationRepo _repo;
  final ScheduleDailyHadithRemindersUseCase _scheduleReminders;

  SetDailyHadithNotificationEnabledUseCase(this._repo, this._scheduleReminders);

  Future<ApiResult<void>> call(bool enabled) async {
    final saved = await _repo.setEnabled(enabled);
    if (saved is ApiFailure) return saved;
    return _scheduleReminders();
  }
}
