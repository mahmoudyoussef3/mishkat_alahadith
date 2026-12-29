import '../../domain/entities/wird_day.dart';
import '../../domain/entities/wird_goals.dart';

/// A day's record as it is stored: `{"l": seconds, "p": [pages], "g": [min, pages]}`.
class WirdDayModel {
  final int listenedSeconds;
  final List<int> pagesRead;
  final int? goalListeningMinutes;
  final int? goalReadingPages;

  const WirdDayModel({
    this.listenedSeconds = 0,
    this.pagesRead = const [],
    this.goalListeningMinutes,
    this.goalReadingPages,
  });

  factory WirdDayModel.fromEntity(WirdDay day) => WirdDayModel(
    listenedSeconds: day.listenedSeconds,
    pagesRead: day.pagesRead,
    goalListeningMinutes: day.goals?.listeningMinutes,
    goalReadingPages: day.goals?.readingPages,
  );

  /// Null when [json] is not a day record, so one damaged entry costs only
  /// that day.
  static WirdDayModel? tryFromJson(Object? json) {
    if (json is! Map) return null;
    final seconds = json['l'];
    final pages = json['p'];
    final goals = json['g'];
    if (seconds is! int || seconds < 0 || pages is! List) return null;
    return WirdDayModel(
      listenedSeconds: seconds,
      pagesRead: [
        for (final page in pages)
          if (page is int) page,
      ],
      goalListeningMinutes:
          goals is List && goals.length == 2 && goals[0] is int
              ? goals[0] as int
              : null,
      goalReadingPages:
          goals is List && goals.length == 2 && goals[1] is int
              ? goals[1] as int
              : null,
    );
  }

  Map<String, Object> toJson() => {
    'l': listenedSeconds,
    'p': pagesRead,
    if (goalListeningMinutes != null && goalReadingPages != null)
      'g': [goalListeningMinutes!, goalReadingPages!],
  };

  WirdDay toEntity(DateTime date) => WirdDay(
    date: date,
    listenedSeconds: listenedSeconds,
    pagesRead: pagesRead,
    goals:
        goalListeningMinutes != null && goalReadingPages != null
            ? WirdGoals.clamped(
              listeningMinutes: goalListeningMinutes!,
              readingPages: goalReadingPages!,
            )
            : null,
  );
}
