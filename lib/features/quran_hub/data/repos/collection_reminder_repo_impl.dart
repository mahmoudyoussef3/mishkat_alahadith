import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_error_handler.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../../domain/entities/collection_reminder.dart';
import '../../domain/repos/collection_reminder_repo.dart';
import '../datasources/collection_reminder_datasource.dart';

class CollectionReminderRepoImpl implements CollectionReminderRepo {
  final CollectionReminderDataSource _reminders;

  CollectionReminderRepoImpl(this._reminders);

  @override
  Future<ApiResult<bool>> isEnabled() => guardApiCall(_reminders.isEnabled);

  @override
  Future<ApiResult<void>> setEnabled(bool enabled) async {
    final result = await guardApiCall(() => _reminders.setEnabled(enabled));
    return switch (result) {
      ApiSuccess(data: true) => const ApiResult.success(null),
      ApiSuccess(data: false) => const ApiResult.failure(
        UnexpectedFailure(FailureMessages.notificationsDenied),
      ),
      ApiFailure(:final failure) => ApiResult.failure(failure),
    };
  }

  @override
  Future<ApiResult<void>> schedule(List<CollectionReminder> reminders) =>
      guardApiCall(() => _reminders.schedule(reminders));

  @override
  Future<ApiResult<void>> cancel() => guardApiCall(_reminders.cancel);
}
