import 'hub_catalog.dart';
import 'hub_reading.dart';

/// How a surah is played.
enum ListenMode {
  /// The reciter's single file of the whole surah, as Quranify plays it.
  surah,

  /// One file per ayah, so the player can follow the text ayah by ayah.
  ayahByAyah,
}

/// What happens when a track ends.
enum ListenRepeat {
  /// On to the next surah of the queue, stopping after the last.
  off,

  /// The same surah (or ayah) again and again.
  one,

  /// On to the next surah, back to the first after the last.
  all,
}

enum ListenSpeed {
  slower(0.75),
  normal(1.0),
  faster(1.25),
  fastest(1.5);

  const ListenSpeed(this.factor);

  final double factor;

  ListenSpeed get next => values[(index + 1) % values.length];
}

/// One file on the player: a whole surah, or one of its ayahs.
class ListenTrack {
  final int surahNumber;
  final String surahNameArabic;
  final String surahNameEnglish;
  final HubReciter reciter;
  final String url;

  /// The ayah, when the surah is played ayah by ayah.
  final int? ayah;

  const ListenTrack({
    required this.surahNumber,
    required this.surahNameArabic,
    required this.surahNameEnglish,
    required this.reciter,
    required this.url,
    this.ayah,
  });

  /// «سورة البقرة».
  String get surahTitle => 'سورة $surahNameArabic';

  @override
  bool operator ==(Object other) =>
      other is ListenTrack && other.url == url && other.ayah == ayah;

  @override
  int get hashCode => Object.hash(url, ayah);
}

/// The surah last listened to, offered again as "continue listening".
class ListenHistory {
  final int surahNumber;
  final int reciterId;

  const ListenHistory({required this.surahNumber, required this.reciterId});

  @override
  bool operator ==(Object other) =>
      other is ListenHistory &&
      other.surahNumber == surahNumber &&
      other.reciterId == reciterId;

  @override
  int get hashCode => Object.hash(surahNumber, reciterId);
}

/// How the listener likes to listen; kept on the device.
class ListenPreferences {
  /// Mishary Rashid Alafasy, the API's first reciter.
  static const int defaultReciterId = 1;

  final int reciterId;
  final ListenMode mode;
  final ListenSpeed speed;
  final ListenRepeat repeat;
  final bool shuffle;
  final List<int> favoriteSurahs;
  final ListenHistory? last;

  const ListenPreferences({
    this.reciterId = defaultReciterId,
    this.mode = ListenMode.surah,
    this.speed = ListenSpeed.normal,
    this.repeat = ListenRepeat.off,
    this.shuffle = false,
    this.favoriteSurahs = const [],
    this.last,
  });

  static const ListenPreferences defaults = ListenPreferences();

  bool isFavorite(int surah) => favoriteSurahs.contains(surah);

  ListenPreferences copyWith({
    int? reciterId,
    ListenMode? mode,
    ListenSpeed? speed,
    ListenRepeat? repeat,
    bool? shuffle,
    List<int>? favoriteSurahs,
    ListenHistory? last,
  }) => ListenPreferences(
    reciterId: reciterId ?? this.reciterId,
    mode: mode ?? this.mode,
    speed: speed ?? this.speed,
    repeat: repeat ?? this.repeat,
    shuffle: shuffle ?? this.shuffle,
    favoriteSurahs: favoriteSurahs ?? this.favoriteSurahs,
    last: last ?? this.last,
  );

  @override
  bool operator ==(Object other) =>
      other is ListenPreferences &&
      other.reciterId == reciterId &&
      other.mode == mode &&
      other.speed == speed &&
      other.repeat == repeat &&
      other.shuffle == shuffle &&
      _sameList(other.favoriteSurahs, favoriteSurahs) &&
      other.last == last;

  @override
  int get hashCode => Object.hash(
    reciterId,
    mode,
    speed,
    repeat,
    shuffle,
    Object.hashAll(favoriteSurahs),
    last,
  );
}

/// How the verse-by-verse reader shows a surah; kept on the device.
class ReadingPreferences {
  final QuranScript script;
  final QuranTranslation translation;
  final bool showTranslation;
  final bool showTransliteration;

  /// Multiplies the Arabic text size, 0.8‥1.6.
  final double arabicScale;

  const ReadingPreferences({
    this.script = QuranScript.tajweed,
    this.translation = QuranTranslation.sahihInternational,
    this.showTranslation = true,
    this.showTransliteration = false,
    this.arabicScale = 1.0,
  });

  static const ReadingPreferences defaults = ReadingPreferences();
  static const double minScale = 0.8;
  static const double maxScale = 1.6;

  ReadingPreferences copyWith({
    QuranScript? script,
    QuranTranslation? translation,
    bool? showTranslation,
    bool? showTransliteration,
    double? arabicScale,
  }) => ReadingPreferences(
    script: script ?? this.script,
    translation: translation ?? this.translation,
    showTranslation: showTranslation ?? this.showTranslation,
    showTransliteration: showTransliteration ?? this.showTransliteration,
    arabicScale: (arabicScale ?? this.arabicScale).clamp(minScale, maxScale),
  );

  @override
  bool operator ==(Object other) =>
      other is ReadingPreferences &&
      other.script == script &&
      other.translation == translation &&
      other.showTranslation == showTranslation &&
      other.showTransliteration == showTransliteration &&
      other.arabicScale == arabicScale;

  @override
  int get hashCode => Object.hash(
    script,
    translation,
    showTranslation,
    showTransliteration,
    arabicScale,
  );
}

/// What the player is doing.
enum ListenStatus { idle, loading, playing, paused, completed }

/// The player's status and the entry of the queue it is on.
class ListenPlayback {
  final ListenStatus status;
  final int? entry;

  const ListenPlayback({required this.status, this.entry});

  @override
  bool operator ==(Object other) =>
      other is ListenPlayback && other.status == status && other.entry == entry;

  @override
  int get hashCode => Object.hash(status, entry);
}

/// Elapsed time and length of the file on the player.
typedef ListenProgress = ({String url, Duration position, Duration duration});

/// A control used outside the app: notification, lock screen, headphones.
enum ListenCommand { play, pause, next, previous, stop }

bool _sameList(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
