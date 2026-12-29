import 'package:mishkat_almasabih/core/domain/entities/explained_hadith.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/daily_hadith.dart';
import '../repos/daily_hadith_repo.dart';
import 'schedule_daily_hadith_reminders_use_case.dart';

/// Prepares "حديث اليوم" for today and the next few days: gives each day
/// still without one a hadith from the backend's random selection, shows
/// today's on Home and on the home screen widget, and schedules the daily
/// notifications.
///
/// Run when the app starts, when Home loads, and on Android once a day in the
/// background. A day keeps the hadith it was given, so the notification, the
/// widget and Home agree all day long.
class SyncDailyHadithUseCase {
  /// Days planned at once, today included: as many hadiths as the backend
  /// sends in one selection.
  static const int daysAhead = 4;

  final DailyHadithRepo _repo;
  final ScheduleDailyHadithRemindersUseCase _scheduleReminders;
  final DateTime Function() _now;

  /// The sync under way. App start and Home both ask for one at launch; two
  /// running at once would each fetch, and could give today two hadiths.
  Future<ApiResult<void>>? _running;

  SyncDailyHadithUseCase(
    this._repo,
    this._scheduleReminders, {
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  Future<ApiResult<void>> call() =>
      _running ??= _sync().whenComplete(() => _running = null);

  Future<ApiResult<void>> _sync() async {
    final failures = <Failure>[];
    final now = _now();
    final today = DateTime(now.year, now.month, now.day);

    final kept = switch (await _repo.getPlannedDays()) {
      ApiSuccess(:final data) => [
        for (final d in data)
          if (!d.day.isBefore(today)) d,
      ],
      // Unreadable: planned again from scratch.
      ApiFailure() => <DailyHadith>[],
    };
    final openDays = [
      for (var i = 0; i < daysAhead; i++)
        if (DateTime(today.year, today.month, today.day + i) case final day
            when !kept.any((d) => d.day == day))
          day,
    ];

    var planned = kept;
    if (openDays.isNotEmpty) {
      switch (await _repo.fetchRandomAhadith()) {
        case ApiFailure(:final failure):
          failures.add(failure);
        case ApiSuccess(:final data):
          planned = planDays(kept, openDays, data);
          if (await _repo.savePlannedDays(planned) case ApiFailure(
            :final failure,
          )) {
            failures.add(failure);
          }
      }
    }

    // Without one for today, the last hadith shown stays until a sync gets
    // through.
    final todays = planned.where((d) => d.day == today).firstOrNull;
    if (todays != null) {
      if (await _repo.showAsToday(todays.hadith) case ApiFailure(
        :final failure,
      )) {
        failures.add(failure);
      }
    }

    if (await _scheduleReminders() case ApiFailure(:final failure)) {
      failures.add(failure);
    }

    return failures.isEmpty
        ? const ApiResult.success(null)
        : ApiResult.failure(failures.first);
  }

  /// [kept] with [openDays] given hadiths from [fetched], in order of day.
  ///
  /// A hadith without text is skipped, as is one already planned, so no two
  /// days show the same hadith. Open days left over when [fetched] runs out
  /// stay open for the next sync.
  static List<DailyHadith> planDays(
    List<DailyHadith> kept,
    List<DateTime> openDays,
    List<ExplainedHadith> fetched,
  ) {
    final seen = {for (final d in kept) _identity(d.hadith)};
    final fresh = [
      for (final hadith in fetched)
        if ((hadith.hadeeth?.trim().isNotEmpty ?? false) &&
            seen.add(_identity(hadith)))
          hadith,
    ];
    return [
      ...kept,
      for (var i = 0; i < openDays.length && i < fresh.length; i++)
        DailyHadith(day: openDays[i], hadith: fresh[i]),
    ]..sort((a, b) => a.day.compareTo(b.day));
  }

  static String _identity(ExplainedHadith hadith) =>
      hadith.id ?? hadith.hadeeth ?? '';
}
