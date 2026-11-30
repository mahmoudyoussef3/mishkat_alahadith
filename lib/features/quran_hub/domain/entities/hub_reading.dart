import 'hub_catalog.dart';

/// The Arabic script a surah is read in.
enum QuranScript {
  uthmani('uthmani'),
  indopak('indopak'),

  /// Uthmani text marked up with the tajweed rule of each letter group.
  tajweed('tajweed');

  const QuranScript(this.key);

  /// The API's value for the `script` parameter.
  final String key;

  static QuranScript fromKey(String? key) =>
      values.firstWhere((s) => s.key == key, orElse: () => uthmani);
}

/// One verse as the API gives it.
class HubVerse {
  /// «2:255».
  final String verseKey;
  final int surahNumber;
  final int ayah;

  /// The Arabic text; in [QuranScript.tajweed], with `<tajweed>` markup.
  final String arabic;

  /// The verse recited by the reciter asked for, when one was.
  final String? audioUrl;

  /// The surah's English name, given by juz listings.
  final String? surahName;

  const HubVerse({
    required this.verseKey,
    required this.surahNumber,
    required this.ayah,
    required this.arabic,
    this.audioUrl,
    this.surahName,
  });

  @override
  bool operator ==(Object other) =>
      other is HubVerse && other.verseKey == verseKey && other.arabic == arabic;

  @override
  int get hashCode => Object.hash(verseKey, arabic);
}

/// A surah opened to read (`GET /api/quran/surah/{n}`).
class SurahReading {
  final HubSurah surah;
  final List<HubVerse> verses;
  final QuranScript script;

  /// The reciter whose verse audio [verses] carry, when one was asked for.
  final int? reciterId;

  const SurahReading({
    required this.surah,
    required this.verses,
    required this.script,
    this.reciterId,
  });
}

/// One ayah studied on its own (`GET /api/quran/surah/{s}/ayah/{a}`).
class AyahDetail {
  final int surahNumber;
  final String surahNameArabic;
  final String surahNameEnglish;
  final HubVerse verse;

  const AyahDetail({
    required this.surahNumber,
    required this.surahNameArabic,
    required this.surahNameEnglish,
    required this.verse,
  });
}

/// A verse picked at random (`GET /api/quran/random`).
class FeaturedAyah {
  final int surahNumber;
  final String surahNameArabic;
  final String surahNameEnglish;
  final HubVerse verse;

  /// The verse from each reciter.
  final List<ReciterAyahAudio> audio;

  const FeaturedAyah({
    required this.surahNumber,
    required this.surahNameArabic,
    required this.surahNameEnglish,
    required this.verse,
    required this.audio,
  });
}

/// One reciter's recording of one ayah.
class ReciterAyahAudio {
  final int reciterId;
  final String reciterName;
  final String reciterNameArabic;
  final ReciterStyle style;
  final String url;

  const ReciterAyahAudio({
    required this.reciterId,
    required this.reciterName,
    required this.reciterNameArabic,
    required this.style,
    required this.url,
  });

  String get displayName =>
      reciterNameArabic.isNotEmpty ? reciterNameArabic : reciterName;
}

/// A juz to read (`GET /api/quran/juz/{n}`).
class JuzReading {
  final int juzNumber;
  final List<HubVerse> verses;

  const JuzReading({required this.juzNumber, required this.verses});
}

/// One word on a Madina mushaf page (`GET /api/quran/page/{n}`).
class MushafWord {
  final int position;
  final String text;

  /// [text] with `<rule class=…>` tajweed markup.
  final String tajweedText;
  final int line;

  /// `word` or `end` (an ayah-end marker).
  final String kind;
  final String verseKey;
  final int surahNumber;
  final int ayahNumber;

  const MushafWord({
    required this.position,
    required this.text,
    required this.tajweedText,
    required this.line,
    required this.kind,
    required this.verseKey,
    required this.surahNumber,
    required this.ayahNumber,
  });

  bool get isAyahEnd => kind == 'end';
}

/// A Madina mushaf page, word by word.
class MushafPageWords {
  final int page;
  final int totalPages;
  final int linesPerPage;
  final List<MushafWord> words;

  const MushafPageWords({
    required this.page,
    required this.totalPages,
    required this.linesPerPage,
    required this.words,
  });

  /// The page's words line by line, in line order; lines with no words
  /// (surah banners) are left out.
  List<(int line, List<MushafWord> words)> get lines {
    final byLine = <int, List<MushafWord>>{};
    for (final word in words) {
      (byLine[word.line] ??= []).add(word);
    }
    final numbers = byLine.keys.toList()..sort();
    return [
      for (final line in numbers)
        (line, byLine[line]!..sort((a, b) => a.position.compareTo(b.position))),
    ];
  }
}
