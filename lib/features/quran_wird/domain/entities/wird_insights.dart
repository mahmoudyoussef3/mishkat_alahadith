import 'wird_goals.dart';

/// How a day stands against the goals.
enum WirdDayStatus {
  /// Nothing listened to or read.
  none,

  /// Some listening or reading, but no goal met yet.
  started,

  /// One of the two goals met: the day keeps the streak.
  kept,

  /// Both goals met.
  complete,
}

/// One day's progress against the goals that applied to it.
class WirdDayProgress {
  final DateTime date;
  final int listenedSeconds;
  final int pagesRead;
  final WirdGoals goals;

  const WirdDayProgress({
    required this.date,
    required this.listenedSeconds,
    required this.pagesRead,
    required this.goals,
  });

  bool get listeningMet => listenedSeconds >= goals.listeningSeconds;

  bool get readingMet => pagesRead >= goals.readingPages;

  /// 0‥1 toward the listening goal.
  double get listeningFraction =>
      (listenedSeconds / goals.listeningSeconds).clamp(0.0, 1.0);

  /// 0‥1 toward the reading goal.
  double get readingFraction =>
      (pagesRead / goals.readingPages).clamp(0.0, 1.0);

  /// Whole minutes listened to.
  int get listenedMinutes => listenedSeconds ~/ 60;

  WirdDayStatus get status {
    if (listeningMet && readingMet) return WirdDayStatus.complete;
    if (listeningMet || readingMet) return WirdDayStatus.kept;
    if (listenedSeconds > 0 || pagesRead > 0) return WirdDayStatus.started;
    return WirdDayStatus.none;
  }

  /// Whether the day counts toward the streak.
  bool get isKept =>
      status == WirdDayStatus.kept || status == WirdDayStatus.complete;
}

/// The wird as the home card and the insights screen show it.
class WirdInsights {
  final WirdGoals goals;
  final WirdDayProgress today;

  /// The last seven days, oldest first, ending with [today].
  final List<WirdDayProgress> week;

  /// Days in a row, up to today or yesterday, on which a goal was met. Today
  /// not yet met does not break it: the day is not over.
  final int currentStreak;
  final int bestStreak;

  /// Days with at least one goal met, over the whole history.
  final int totalDaysKept;

  const WirdInsights({
    required this.goals,
    required this.today,
    required this.week,
    required this.currentStreak,
    required this.bestStreak,
    required this.totalDaysKept,
  });

  int get weekListenedSeconds =>
      week.fold(0, (sum, day) => sum + day.listenedSeconds);

  int get weekPagesRead => week.fold(0, (sum, day) => sum + day.pagesRead);

  int get weekDaysKept => week.where((day) => day.isKept).length;
}
