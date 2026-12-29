import '../entities/wird_day.dart';
import '../entities/wird_goals.dart';
import '../entities/wird_insights.dart';

/// Turns the days on record into streaks and the week's progress.
abstract final class WirdInsightsCalculator {
  static const int weekLength = 7;

  /// [days] may be in any order, with gaps; a day missing is a day nothing
  /// was done. [goals] judge the days that carry none of their own.
  static WirdInsights calculate({
    required Iterable<WirdDay> days,
    required WirdGoals goals,
    required DateTime now,
  }) {
    final byKey = {for (final day in days) WirdDay.keyOf(day.date): day};

    WirdDayProgress progressOn(DateTime date) {
      final day = byKey[WirdDay.keyOf(date)];
      return WirdDayProgress(
        date: date,
        listenedSeconds: day?.listenedSeconds ?? 0,
        pagesRead: day?.pagesCount ?? 0,
        goals: day?.goals ?? goals,
      );
    }

    final today = WirdDay.dateOnly(now);
    final todayProgress = progressOn(today);

    final week = [
      for (var back = weekLength - 1; back >= 0; back--)
        progressOn(WirdDay.shiftDays(today, back)),
    ];

    // Today still counts toward the streak when kept, but is not held
    // against it while it can still be.
    var streak = 0;
    var cursor = todayProgress.isKept ? today : WirdDay.shiftDays(today, 1);
    while (progressOn(cursor).isKept) {
      streak++;
      cursor = WirdDay.shiftDays(cursor, 1);
    }

    final keptDates =
        [
          for (final day in byKey.values)
            if (progressOn(day.date).isKept) day.date,
        ]..sort();

    var best = 0;
    var run = 0;
    DateTime? previous;
    for (final date in keptDates) {
      run = previous != null && _daysBetween(previous, date) == 1 ? run + 1 : 1;
      if (run > best) best = run;
      previous = date;
    }

    return WirdInsights(
      goals: goals,
      today: todayProgress,
      week: week,
      currentStreak: streak,
      bestStreak: best > streak ? best : streak,
      totalDaysKept: keptDates.length,
    );
  }

  /// Whole calendar days from [from] to [to]. Through UTC, which has no
  /// daylight saving, so a day is never 23 or 25 hours.
  static int _daysBetween(DateTime from, DateTime to) =>
      DateTime.utc(
        to.year,
        to.month,
        to.day,
      ).difference(DateTime.utc(from.year, from.month, from.day)).inDays;
}
