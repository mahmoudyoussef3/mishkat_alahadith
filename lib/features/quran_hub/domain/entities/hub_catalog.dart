/// Where a surah was revealed.
enum RevelationPlace {
  makkah,
  madinah;

  static RevelationPlace parse(String value) =>
      value.toLowerCase().startsWith('mad') ? madinah : makkah;
}

/// A surah as the UmmahAPI catalogue describes it
/// (`GET /api/quran/surahs`).
class HubSurah {
  final int number;
  final String nameArabic;
  final String nameEnglish;

  /// The transliterated name with diacritics, e.g. «Al-Fātiĥah».
  final String nameComplex;

  /// What the name means, e.g. «The Opener».
  final String nameTranslation;
  final RevelationPlace revelationPlace;
  final int revelationOrder;
  final int versesCount;
  final int startPage;
  final int endPage;

  /// Whether the surah opens with the basmala as a separate line.
  final bool bismillahPre;

  const HubSurah({
    required this.number,
    required this.nameArabic,
    required this.nameEnglish,
    required this.nameComplex,
    required this.nameTranslation,
    required this.revelationPlace,
    required this.revelationOrder,
    required this.versesCount,
    required this.startPage,
    required this.endPage,
    required this.bismillahPre,
  });

  /// The surah of [number] in [surahs], or null.
  static HubSurah? numbered(List<HubSurah> surahs, int? number) {
    if (number == null) return null;
    for (final surah in surahs) {
      if (surah.number == number) return surah;
    }
    return null;
  }

  @override
  bool operator ==(Object other) => other is HubSurah && other.number == number;

  @override
  int get hashCode => number.hashCode;
}

/// Recitation style.
enum ReciterStyle {
  murattal,

  /// Slow and melodic, for learning tajweed.
  mujawwad;

  static ReciterStyle parse(String value) =>
      value.toLowerCase().startsWith('mujaw') ? mujawwad : murattal;
}

/// One of the API's reciters (`GET /api/quran/reciters`).
class HubReciter {
  final int id;
  final String name;
  final String nameArabic;
  final ReciterStyle style;

  const HubReciter({
    required this.id,
    required this.name,
    required this.nameArabic,
    required this.style,
  });

  /// The Arabic name, or the English one when the API has none.
  String get displayName => nameArabic.isNotEmpty ? nameArabic : name;

  /// The reciter of [id] in [reciters], or null.
  static HubReciter? withId(List<HubReciter> reciters, int? id) {
    if (id == null) return null;
    for (final reciter in reciters) {
      if (reciter.id == id) return reciter;
    }
    return null;
  }

  @override
  bool operator ==(Object other) => other is HubReciter && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

/// What the Quran service offers (`GET /api/quran`).
class QuranLibraryInfo {
  final int totalSurahs;
  final int totalVerses;
  final int totalJuzs;
  final int totalPages;
  final List<String> translations;
  final List<String> scripts;
  final int recitersCount;
  final String attribution;

  const QuranLibraryInfo({
    required this.totalSurahs,
    required this.totalVerses,
    required this.totalJuzs,
    required this.totalPages,
    required this.translations,
    required this.scripts,
    required this.recitersCount,
    required this.attribution,
  });
}
