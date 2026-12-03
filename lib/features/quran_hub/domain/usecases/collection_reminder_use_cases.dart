import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/collection_reminder.dart';
import '../repos/collection_reminder_repo.dart';

class GetCollectionRemindersEnabledUseCase {
  final CollectionReminderRepo _repo;

  GetCollectionRemindersEnabledUseCase(this._repo);

  Future<ApiResult<bool>> call() => _repo.isEnabled();
}

/// Keeps the collection reminders in line with the listener's choice: every
/// one of [reminders] pending while it is on, none while it is off.
///
/// Run when the app starts too, so a reminder lost along the way, or held
/// back while the permission was off, is set again.
class SyncCollectionRemindersUseCase {
  final CollectionReminderRepo _repo;
  final List<CollectionReminder> _reminders;

  SyncCollectionRemindersUseCase(
    this._repo, {
    List<CollectionReminder> reminders = CollectionReminder.all,
  }) : _reminders = reminders;

  Future<ApiResult<void>> call() async {
    switch (await _repo.isEnabled()) {
      case ApiFailure(:final failure):
        return ApiResult.failure(failure);
      case ApiSuccess(data: true):
        return _repo.schedule(_reminders);
      case ApiSuccess(data: false):
        return _repo.cancel();
    }
  }
}

/// Turns the collection reminders on, scheduling them at once, or off,
/// clearing them.
class SetCollectionRemindersEnabledUseCase {
  final CollectionReminderRepo _repo;
  final SyncCollectionRemindersUseCase _sync;

  SetCollectionRemindersEnabledUseCase(this._repo, this._sync);

  Future<ApiResult<void>> call(bool enabled) async {
    final saved = await _repo.setEnabled(enabled);
    if (saved is ApiFailure) return saved;
    return _sync();
  }
}
