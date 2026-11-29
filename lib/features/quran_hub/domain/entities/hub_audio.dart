import 'hub_catalog.dart';

/// One ayah's file in a reciter's ayah-by-ayah recording.
class AyahAudioRef {
  final String verseKey;
  final int ayah;
  final String url;

  const AyahAudioRef({
    required this.verseKey,
    required this.ayah,
    required this.url,
  });
}

/// A surah as one reciter recorded it
/// (`GET /api/quran/audio/{surah}?reciter={id}`): the whole surah in one
/// file, and ayah by ayah.
class SurahAudio {
  final int surahNumber;
  final String surahNameArabic;
  final String surahNameEnglish;
  final HubReciter reciter;
  final String fullSurahUrl;
  final List<AyahAudioRef> ayahs;

  const SurahAudio({
    required this.surahNumber,
    required this.surahNameArabic,
    required this.surahNameEnglish,
    required this.reciter,
    required this.fullSurahUrl,
    required this.ayahs,
  });
}

/// A surah's whole-surah file from each reciter
/// (`GET /api/quran/audio/{surah}`).
class SurahRecitations {
  final int surahNumber;
  final String surahNameArabic;
  final String surahNameEnglish;
  final int versesCount;
  final List<(HubReciter reciter, String url)> recordings;

  const SurahRecitations({
    required this.surahNumber,
    required this.surahNameArabic,
    required this.surahNameEnglish,
    required this.versesCount,
    required this.recordings,
  });
}
