/// Whether a recitation of the Quran is sounding right now.
abstract class QuranListeningActivityRepo {
  /// True while a recitation plays, false when it pauses, stops, or gives
  /// way to other audio. Only changes are sent.
  Stream<bool> get isListening;
}
