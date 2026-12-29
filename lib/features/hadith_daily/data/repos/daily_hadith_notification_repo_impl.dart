import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_error_handler.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../../domain/entities/daily_hadith.dart';
import '../../domain/repos/daily_hadith_notification_repo.dart';
import '../datasources/daily_hadith_reminder_datasource.dart';
import '../mappers/daily_hadith_mappers.dart';

class DailyHadithNotificationRepoImpl implements DailyHadithNotificationRepo {
  final DailyHadithReminderDataSource _dataSource;

  DailyHadithNotificationRepoImpl(this._dataSource);

  @override
  Future<ApiResult<bool>> isEnabled() => guardApiCall(_dataSource.isEnabled);

  @override
  Future<ApiResult<void>> setEnabled(bool enabled) async {
    final result = await guardApiCall(() => _dataSource.setEnabled(enabled));
    return switch (result) {
      ApiSuccess(data: true) => const ApiResult.success(null),
      ApiSuccess(data: false) => const ApiResult.failure(
        UnexpectedFailure(FailureMessages.notificationsDenied),
      ),
      ApiFailure(:final failure) => ApiResult.failure(failure),
    };
  }

  @override
  Future<ApiResult<void>> scheduleReminders(
    List<DailyHadithReminder> reminders,
  ) => guardApiCall(
    () => _dataSource.schedule([for (final r in reminders) r.toNotification()]),
  );

  @override
  Future<ApiResult<void>> cancelReminders() =>
      guardApiCall(_dataSource.cancelAll);
}
