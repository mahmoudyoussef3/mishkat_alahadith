import 'wird_goals.dart';

/// What the reader did on one calendar day, with the goals that applied.
class WirdDay {
  /// Local midnight of the day.
  final DateTime date;
  final int listenedSeconds;

  /// The mushaf pages read, each once, in order.
  final List<int> pagesRead;

  /// The goals in force when the day was last written. Kept with the day, so
  /// raising a goal later does not undo a streak already earned. Null for a
  /// day nothing was written on, which the current goals then judge.
  final WirdGoals? goals;

  const WirdDay({
    required this.date,
    this.listenedSeconds = 0,
    this.pagesRead = const [],
    this.goals,
  });

  factory WirdDay.empty(DateTime date) => WirdDay(date: dateOnly(date));

  /// [moment] without its time of day.
  static DateTime dateOnly(DateTime moment) =>
      DateTime(moment.year, moment.month, moment.day);

  /// The same day [days] earlier (or later when negative), built from the
  /// date so a daylight saving change cannot move it off midnight.
  static DateTime shiftDays(DateTime date, int days) =>
      DateTime(date.year, date.month, date.day - days);

  /// «2026-12-01», the day's key in storage.
  static String keyOf(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  int get pagesCount => pagesRead.length;

  WirdDay addListening(int seconds, WirdGoals goals) => WirdDay(
    date: date,
    listenedSeconds: listenedSeconds + (seconds < 0 ? 0 : seconds),
    pagesRead: pagesRead,
    goals: goals,
  );

  /// Reading a page twice in a day counts once.
  WirdDay addPage(int page, WirdGoals goals) => WirdDay(
    date: date,
    listenedSeconds: listenedSeconds,
    pagesRead:
        pagesRead.contains(page) ? pagesRead : ([...pagesRead, page]..sort()),
    goals: goals,
  );

  WirdDay withGoals(WirdGoals goals) => WirdDay(
    date: date,
    listenedSeconds: listenedSeconds,
    pagesRead: pagesRead,
    goals: goals,
  );

  @override
  bool operator ==(Object other) =>
      other is WirdDay &&
      other.date == date &&
      other.listenedSeconds == listenedSeconds &&
      other.goals == goals &&
      _sameList(other.pagesRead, pagesRead);

  @override
  int get hashCode =>
      Object.hash(date, listenedSeconds, goals, Object.hashAll(pagesRead));
}

bool _sameList(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
