/// Where a recitation was started, which decides the screen a tap on it
/// opens.
enum QuranPlayerSource {
  /// The Quran hub's listening player.
  hub,

  /// The mushaf's recitation.
  mushaf,
}

/// A recitation of the Quran on the app's player, playing or paused.
class QuranNowPlaying {
  final QuranPlayerSource source;

  /// The surah, and the ayah where it plays one at a time.
  final String title;

  /// The reciter, when known.
  final String? subtitle;

  final bool playing;

  const QuranNowPlaying({
    required this.source,
    required this.title,
    required this.playing,
    this.subtitle,
  });

  @override
  bool operator ==(Object other) =>
      other is QuranNowPlaying &&
      other.source == source &&
      other.title == title &&
      other.subtitle == subtitle &&
      other.playing == playing;

  @override
  int get hashCode => Object.hash(source, title, subtitle, playing);
}
