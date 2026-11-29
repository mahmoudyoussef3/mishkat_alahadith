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

/// The translations the API carries, by its key.
enum QuranTranslation {
  sahihInternational('sahih_international', 'English', 'Sahih International'),
  pickthall('pickthall', 'English', 'Pickthall'),
  yusufAli('yusuf_ali', 'English', 'Yusuf Ali'),
  urdu('urdu', 'اردو', 'Urdu', rtl: true),
  turkish('turkish', 'Türkçe', 'Turkish'),
  indonesian('indonesian', 'Bahasa Indonesia', 'Indonesian'),
  french('french', 'Français', 'French'),
  german('german', 'Deutsch', 'German'),
  bengali('bengali', 'বাংলা', 'Bengali'),
  spanish('spanish', 'Español', 'Spanish'),
  malay('malay', 'Bahasa Melayu', 'Malay'),
  bosnian('bosnian', 'Bosanski', 'Bosnian');

  const QuranTranslation(
    this.key,
    this.language,
    this.label, {
    this.rtl = false,
  });

  /// The API's key.
  final String key;

  /// The language, in itself.
  final String language;

  /// The edition's name.
  final String label;

  /// Whether the translation is written right to left.
  final bool rtl;

  static QuranTranslation fromKey(String? key) => values.firstWhere(
    (t) => t.key == key,
    orElse: () => sahihInternational,
  );

  static QuranTranslation? tryKey(String? key) {
    for (final translation in values) {
      if (translation.key == key) return translation;
    }
    return null;
  }
}

/// One verse as the API gives it.
class HubVerse {
  /// «2:255».
  final String verseKey;
  final int surahNumber;
  final int ayah;

  /// The Arabic text; in [QuranScript.tajweed], with `<tajweed>` markup.
  final String arabic;
  final String transliteration;

  /// Translations by [QuranTranslation.key]; one or all of them.
  final Map<String, String> translations;

  /// The verse recited by the reciter asked for, when one was.
  final String? audioUrl;

  /// The surah's English name, given by juz listings.
  final String? surahName;

  const HubVerse({
    required this.verseKey,
    required this.surahNumber,
    required this.ayah,
    required this.arabic,
    required this.transliteration,
    required this.translations,
    this.audioUrl,
    this.surahName,
  });

  /// [translation]'s text, or the first one carried.
  String? translationIn(QuranTranslation translation) =>
      translations[translation.key] ?? translations.values.firstOrNull;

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
  final QuranTranslation translation;

  /// The reciter whose verse audio [verses] carry, when one was asked for.
  final int? reciterId;

  const SurahReading({
    required this.surah,
    required this.verses,
    required this.script,
    required this.translation,
    this.reciterId,
  });
}

/// One ayah studied on its own (`GET /api/quran/surah/{s}/ayah/{a}`), with
/// every translation.
class AyahDetail {
  final int surahNumber;
  final String surahNameArabic;
  final String surahNameEnglish;
  final String surahNameTranslation;
  final HubVerse verse;

  const AyahDetail({
    required this.surahNumber,
    required this.surahNameArabic,
    required this.surahNameEnglish,
    required this.surahNameTranslation,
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

/// A verse found by a search (`GET /api/quran/search`).
class HubSearchHit {
  final String verseKey;
  final int surahNumber;
  final String surahName;
  final int ayah;
  final String arabic;
  final String transliteration;

  /// Where the query was found: `arabic`, `transliteration` or a
  /// translation key.
  final String matchedIn;
  final String translation;
  final String translationSource;

  const HubSearchHit({
    required this.verseKey,
    required this.surahNumber,
    required this.surahName,
    required this.ayah,
    required this.arabic,
    required this.transliteration,
    required this.matchedIn,
    required this.translation,
    required this.translationSource,
  });
}

class HubSearchResults {
  final String query;
  final List<HubSearchHit> hits;

  const HubSearchResults({required this.query, required this.hits});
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

/// One word of an ayah, with its transliteration and meaning
/// (`GET /api/quran/words/…`).
class QuranWord {
  final int position;
  final String arabic;
  final String transliteration;
  final String translation;

  const QuranWord({
    required this.position,
    required this.arabic,
    required this.transliteration,
    required this.translation,
  });
}

class AyahWords {
  final int surah;
  final int ayah;
  final String verseKey;
  final List<QuranWord> words;

  const AyahWords({
    required this.surah,
    required this.ayah,
    required this.verseKey,
    required this.words,
  });
}

class SurahWords {
  final int surah;
  final List<AyahWords> verses;

  const SurahWords({required this.surah, required this.verses});
}
