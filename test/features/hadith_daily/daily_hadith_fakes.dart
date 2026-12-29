import 'dart:async';

import 'package:mishkat_almasabih/core/domain/entities/explained_hadith.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/hadith_daily/domain/entities/daily_hadith.dart';
import 'package:mishkat_almasabih/features/hadith_daily/domain/repos/daily_hadith_notification_repo.dart';
import 'package:mishkat_almasabih/features/hadith_daily/domain/repos/daily_hadith_repo.dart';

ExplainedHadith hadith(String id) =>
    ExplainedHadith(id: id, hadeeth: 'نص الحديث $id');

DailyHadith dailyHadithOn(DateTime day, String id) =>
    DailyHadith(day: day, hadith: hadith(id));

/// Keeps the planned days and today's hadith in memory, and hands out
/// [selection] for each fetch.
class FakeDailyHadithRepo implements DailyHadithRepo {
  List<ExplainedHadith> selection;
  List<DailyHadith> planned;
  ExplainedHadith? shown;

  bool failFetch;
  bool failPlannedRead;
  bool failPlannedSave;
  bool failShow;

  /// When set, reading the planned days waits until it completes.
  Completer<void>? plannedDaysGate;

  int fetchCalls = 0;
  final List<List<DailyHadith>> savedPlans = [];

  FakeDailyHadithRepo({
    List<ExplainedHadith>? selection,
    List<DailyHadith>? planned,
    this.shown,
    this.failFetch = false,
    this.failPlannedRead = false,
    this.failPlannedSave = false,
    this.failShow = false,
  }) : selection =
           selection ?? [hadith('a'), hadith('b'), hadith('c'), hadith('d')],
       planned = planned ?? [];

  @override
  Future<ExplainedHadith?> getSavedHadith() async => shown;

  @override
  Future<ApiResult<ExplainedHadith>> fetchAndSaveHadith(String id) =>
      throw UnimplementedError();

  @override
  Future<ApiResult<List<ExplainedHadith>>> fetchRandomAhadith() async {
    fetchCalls++;
    // Lets a second caller in while this fetch is still under way.
    await Future<void>.delayed(Duration.zero);
    if (failFetch) return const ApiResult.failure(NetworkFailure());
    return ApiResult.success(selection);
  }

  @override
  Future<ApiResult<List<DailyHadith>>> getPlannedDays() async {
    await plannedDaysGate?.future;
    if (failPlannedRead) {
      return const ApiResult.failure(UnexpectedFailure('unreadable'));
    }
    return ApiResult.success(planned);
  }

  @override
  Future<ApiResult<void>> savePlannedDays(List<DailyHadith> days) async {
    if (failPlannedSave) {
      return const ApiResult.failure(UnexpectedFailure('disk full'));
    }
    savedPlans.add(days);
    planned = days;
    return const ApiResult.success(null);
  }

  @override
  Future<ApiResult<void>> showAsToday(ExplainedHadith hadith) async {
    if (failShow) return const ApiResult.failure(UnexpectedFailure('widget'));
    shown = hadith;
    return const ApiResult.success(null);
  }
}

/// Records the reminders scheduled and cancelled.
class FakeDailyHadithNotificationRepo implements DailyHadithNotificationRepo {
  bool enabled;
  bool permissionGranted;
  bool failEnabledRead;
  bool failSchedule;

  final List<List<DailyHadithReminder>> scheduled = [];
  final List<bool> savedChoices = [];
  int cancelCalls = 0;

  FakeDailyHadithNotificationRepo({
    this.enabled = true,
    this.permissionGranted = true,
    this.failEnabledRead = false,
    this.failSchedule = false,
  });

  @override
  Future<ApiResult<bool>> isEnabled() async {
    if (failEnabledRead) {
      return const ApiResult.failure(UnexpectedFailure('unreadable'));
    }
    return ApiResult.success(enabled);
  }

  @override
  Future<ApiResult<void>> setEnabled(bool enabled) async {
    if (enabled && !permissionGranted) {
      return const ApiResult.failure(
        UnexpectedFailure(FailureMessages.notificationsDenied),
      );
    }
    savedChoices.add(enabled);
    this.enabled = enabled;
    return const ApiResult.success(null);
  }

  @override
  Future<ApiResult<void>> scheduleReminders(
    List<DailyHadithReminder> reminders,
  ) async {
    if (failSchedule) {
      return const ApiResult.failure(UnexpectedFailure('plugin'));
    }
    scheduled.add(reminders);
    return const ApiResult.success(null);
  }

  @override
  Future<ApiResult<void>> cancelReminders() async {
    cancelCalls++;
    return const ApiResult.success(null);
  }
}
