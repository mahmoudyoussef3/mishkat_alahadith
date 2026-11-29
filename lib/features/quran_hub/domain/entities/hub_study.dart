/// A verse in the mutashabihat (similar verses) dataset.
class SimilarVerse {
  final String verseKey;
  final int surah;
  final int ayah;
  final String surahNameArabic;
  final String surahNameEnglish;
  final String arabic;
  final String translation;

  const SimilarVerse({
    required this.verseKey,
    required this.surah,
    required this.ayah,
    required this.surahNameArabic,
    required this.surahNameEnglish,
    required this.arabic,
    required this.translation,
  });
}

/// A verse and the verses it is easily confused with.
class MutashabihEntry {
  final SimilarVerse verse;
  final List<SimilarVerse> similar;

  const MutashabihEntry({required this.verse, required this.similar});
}

/// What the dataset holds (`GET /api/quran/mutashabihat`).
class MutashabihatOverview {
  final String description;
  final int totalEntries;
  final int totalPairs;
  final int surahsInvolved;
  final String attribution;

  const MutashabihatOverview({
    required this.description,
    required this.totalEntries,
    required this.totalPairs,
    required this.surahsInvolved,
    required this.attribution,
  });
}

/// One page of a surah's similar verses
/// (`GET /api/quran/mutashabihat/{surah}`).
class MutashabihatPage {
  final int surah;
  final String surahNameArabic;
  final int total;
  final int page;
  final int totalPages;
  final List<MutashabihEntry> entries;

  const MutashabihatPage({
    required this.surah,
    required this.surahNameArabic,
    required this.total,
    required this.page,
    required this.totalPages,
    required this.entries,
  });

  bool get hasMore => page < totalPages;
}

/// A source of tafsir (`GET /api/tafsir`).
class TafsirSource {
  /// `ibn_kathir`, `maarif`, `muyassar`, `ibn_kathir_ar`.
  final String key;
  final String name;

  /// `english` or `arabic`.
  final String language;
  final String author;

  const TafsirSource({
    required this.key,
    required this.name,
    required this.language,
    required this.author,
  });

  bool get isArabic => language.toLowerCase() == 'arabic';

  @override
  bool operator ==(Object other) => other is TafsirSource && other.key == key;

  @override
  int get hashCode => key.hashCode;
}

/// One source's commentary on one ayah.
class AyahTafsir {
  final String verseKey;
  final TafsirSource source;
  final String text;

  const AyahTafsir({
    required this.verseKey,
    required this.source,
    required this.text,
  });
}

/// One source's commentary on a whole surah
/// (`GET /api/tafsir/{key}/surah/{n}`).
class SurahTafsir {
  final int surah;
  final TafsirSource source;
  final List<({int ayah, String verseKey, String text})> verses;

  const SurahTafsir({
    required this.surah,
    required this.source,
    required this.verses,
  });
}
