/// What the reader commits to each day: minutes of recitation to listen to
/// and pages of the mushaf to read.
class WirdGoals {
  static const int minListeningMinutes = 5;
  static const int maxListeningMinutes = 180;
  static const int minReadingPages = 1;
  static const int maxReadingPages = 60;

  static const WirdGoals defaults = WirdGoals();

  /// Quick picks offered in the goal editor.
  static const List<int> listeningPresets = [5, 10, 15, 30, 60];

  /// 1 page, 2 (a quarter of a juz is 5), 5, 10 and 20 (a whole juz).
  static const List<int> readingPresets = [1, 2, 5, 10, 20];

  final int listeningMinutes;
  final int readingPages;

  /// Goals are kept inside their limits, so a stored or typed value can
  /// never make a goal impossible or meaningless.
  const WirdGoals({this.listeningMinutes = 15, this.readingPages = 2})
    : assert(listeningMinutes >= 0),
      assert(readingPages >= 0);

  factory WirdGoals.clamped({
    required int listeningMinutes,
    required int readingPages,
  }) => WirdGoals(
    listeningMinutes: listeningMinutes.clamp(
      minListeningMinutes,
      maxListeningMinutes,
    ),
    readingPages: readingPages.clamp(minReadingPages, maxReadingPages),
  );

  int get listeningSeconds => listeningMinutes * 60;

  WirdGoals copyWith({int? listeningMinutes, int? readingPages}) =>
      WirdGoals.clamped(
        listeningMinutes: listeningMinutes ?? this.listeningMinutes,
        readingPages: readingPages ?? this.readingPages,
      );

  @override
  bool operator ==(Object other) =>
      other is WirdGoals &&
      other.listeningMinutes == listeningMinutes &&
      other.readingPages == readingPages;

  @override
  int get hashCode => Object.hash(listeningMinutes, readingPages);
}
