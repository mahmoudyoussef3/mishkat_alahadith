/// Every endpoint of UmmahAPI (https://ummahapi.com/api/docs), the free
/// Islamic REST API the app's "Ummah" features read from.
///
/// Each one is marked with what serves it in the app:
///
/// * **NEW** — added with the UmmahAPI integration; the feature named reads it.
/// * **ALREADY IMPLEMENTED** — the app had this before, from another source
///   (the bundled mushaf, AlQuran Cloud, the app's own hadith backend, the
///   `adhan` and `flutter_qiblah` packages…). That implementation is left
///   as it is; where the UmmahAPI version adds something the old one lacks
///   (English translations, a monthly timetable, reciter comparison…), the
///   new feature uses it alongside, never in place of, the old one.
///
/// Paths are relative to [UmmahApiEndpoints.baseUrl]; `{x}` segments are
/// filled by the builders below, which only ever take numbers or keys
/// checked against [isSafeKey], so a value can never reshape a request.
abstract final class UmmahApiEndpoints {
  static const String baseUrl = 'https://ummahapi.com';

  // ── Quran ────────────────────────────────────────────────────────────────

  /// NEW — `quran_hub`: library stats strip (surahs, verses, translations,
  /// reciters). ALREADY IMPLEMENTED in part: `QuranMetrics` (bundled).
  static const String quranInfo = '/api/quran';

  /// NEW — `quran_hub`: surah catalogue with English names, translation of
  /// the name and page range. ALREADY IMPLEMENTED: `QuranRepo.getSurahs`
  /// (bundled mushaf text, Arabic only).
  static const String quranSurahs = '/api/quran/surahs';

  /// NEW — `quran_hub`: verse-by-verse reader with translation,
  /// transliteration, tajweed script and per-verse audio. ALREADY
  /// IMPLEMENTED: the mushaf reader (`MushafReaderScreen`, bundled text).
  static String quranSurah(int number) => '/api/quran/surah/$number';

  /// NEW — `quran_hub`: one ayah with every translation and every reciter.
  static String quranAyah(int surah, int ayah) =>
      '/api/quran/surah/$surah/ayah/$ayah';

  /// NEW — `quran_hub`: "ayah of the moment" hero card. ALREADY IMPLEMENTED
  /// in part: `QuranReflectionCard` (AlQuran Cloud random ayah).
  static const String quranRandom = '/api/quran/random';

  /// NEW — `quran_hub`: search across translations and transliteration.
  /// ALREADY IMPLEMENTED: `QuranSearchScreen` (Arabic text and tafsir).
  static const String quranSearch = '/api/quran/search';

  /// NEW — `quran_hub`: juz reading list for daily portions. ALREADY
  /// IMPLEMENTED: juz index of the mushaf reader (bundled).
  static String quranJuz(int number) => '/api/quran/juz/$number';

  /// NEW — `quran_hub`: word-level Madina mushaf page with tajweed markup.
  /// ALREADY IMPLEMENTED: page rendering of `mushaf_text` (bundled).
  static String quranPage(int number) => '/api/quran/page/$number';

  /// NEW — `quran_hub`: the 13 reciters, with Arabic names and style.
  /// ALREADY IMPLEMENTED: reciter editions from AlQuran Cloud.
  static const String quranReciters = '/api/quran/reciters';

  /// NEW — `quran_hub`: full-surah streams (Quranify-style player) and,
  /// with a reciter, ayah-by-ayah files. ALREADY IMPLEMENTED: ayah-by-ayah
  /// recitation through AlQuran Cloud (`QuranRecitationCubit`).
  static String quranSurahAudio(int surah) => '/api/quran/audio/$surah';

  /// NEW — `quran_hub`: one ayah from every reciter, to compare them.
  static String quranAyahAudio(int surah, int ayah) =>
      '/api/quran/audio/$surah/$ayah';

  // ── Word by word ─────────────────────────────────────────────────────────

  /// NEW — `quran_hub`: per-word Arabic, transliteration and meaning.
  static String quranAyahWords(int surah, int ayah) =>
      '/api/quran/words/$surah/$ayah';

  /// NEW — `quran_hub`: word-by-word study of a whole surah.
  static String quranSurahWords(int surah) => '/api/quran/words/$surah';

  // ── Mutashabihat ─────────────────────────────────────────────────────────

  /// NEW — `quran_hub`: dataset overview for the huffaz' revision screen.
  static const String mutashabihatInfo = '/api/quran/mutashabihat';

  /// NEW — `quran_hub`: "which verse is it?" revision card.
  static const String mutashabihatRandom = '/api/quran/mutashabihat/random';

  /// NEW — `quran_hub`: paginated similar verses of one surah.
  static String mutashabihatOfSurah(int surah) =>
      '/api/quran/mutashabihat/$surah';

  /// NEW — `quran_hub`: verses similar to one ayah; 404 means none known.
  static String mutashabihatOfAyah(int surah, int ayah) =>
      '/api/quran/mutashabihat/$surah/$ayah';

  // ── Tafsir ───────────────────────────────────────────────────────────────

  /// NEW — `quran_hub`: the four tafsir sources. ALREADY IMPLEMENTED: tafsir
  /// editions from AlQuran Cloud (`SurahTafsirScreen`, ayah sheet).
  static const String tafsirSources = '/api/tafsir';

  /// NEW — `quran_hub`: one ayah's tafsir; `all` for every source at once.
  static String tafsirOfAyah(String tafsir, int surah, int ayah) =>
      '/api/tafsir/${_key(tafsir)}/surah/$surah/ayah/$ayah';

  /// NEW — `quran_hub`: a whole surah's tafsir from one source.
  static String tafsirOfSurah(String tafsir, int surah) =>
      '/api/tafsir/${_key(tafsir)}/surah/$surah';

  // ── Hadith ───────────────────────────────────────────────────────────────

  /// NEW — `hadith_explorer` (English translations). ALREADY IMPLEMENTED:
  /// the app's own hadith library (`library`, `chapters`, `ahadith`).
  static const String hadithCollections = '/api/hadith/collections';

  /// NEW — `hadith_explorer`. ALREADY IMPLEMENTED: `random_ahadith`.
  static const String hadithRandom = '/api/hadith/random';

  /// NEW — `hadith_explorer` (English text search). ALREADY IMPLEMENTED:
  /// Arabic search (`search`, `search_with_filters`).
  static const String hadithSearch = '/api/hadith/search';

  /// NEW — `hadith_explorer`: paginated browse of one collection.
  static String hadithCollection(String collection) =>
      '/api/hadith/${_key(collection)}';

  /// NEW — `hadith_explorer`: one hadith by number (may be decimal, e.g.
  /// `2787.2`).
  static String hadithByNumber(String collection, String number) =>
      '/api/hadith/${_key(collection)}/${_hadithNumber(number)}';

  // ── Prayer times ─────────────────────────────────────────────────────────

  /// NEW — `prayer_timetable`: today with the server's current/next prayer.
  /// ALREADY IMPLEMENTED: `prayer_times` (computed on device with `adhan`).
  static const String prayerTimes = '/api/prayer-times';

  /// NEW — `prayer_timetable`: method descriptions.
  static const String prayerMethods = '/api/prayer-methods';

  /// NEW — `prayer_timetable`: methods with aliases, angles, madhabs and
  /// high-latitude rules, for the settings sheet.
  static const String prayerTimesMethods = '/api/prayer-times/methods';

  /// NEW — `prayer_timetable`: a whole month's timetable.
  static const String prayerTimesMonth = '/api/prayer-times/month';

  /// NEW — `prayer_timetable`: Suhoor/Iftar for every day of Ramadan.
  /// ALREADY IMPLEMENTED in part: `ramadan_tasks` (worship tracker only).
  static String ramadan(int year) => '/api/ramadan/$year';

  // ── Qibla ────────────────────────────────────────────────────────────────

  /// NEW — `prayer_timetable`: bearing and distance to the Kaaba. ALREADY
  /// IMPLEMENTED: live compass (`qiblah_finder`, `flutter_qiblah`).
  static const String qibla = '/api/qibla';

  // ── Islamic calendar ─────────────────────────────────────────────────────

  /// NEW — `islamic_calendar`: Gregorian → Hijri converter. ALREADY
  /// IMPLEMENTED in part: `hijri_date` (today only, `hijri` package).
  static const String hijriDate = '/api/hijri-date';

  /// NEW — `islamic_calendar`: Hijri → Gregorian converter.
  static const String gregorianDate = '/api/gregorian-date';

  /// NEW — `islamic_calendar`: today's Hijri date for the calendar header.
  /// ALREADY IMPLEMENTED: `hijri_date` (computed on device).
  static const String todayHijri = '/api/today-hijri';

  /// NEW — `islamic_calendar`: the twelve months and their significance.
  static const String islamicMonths = '/api/islamic-months';

  /// NEW — `islamic_calendar`: major events and the next one.
  static const String islamicEvents = '/api/islamic-events';

  // ── Duas ─────────────────────────────────────────────────────────────────

  /// NEW — `duas` (with English translation and sources). ALREADY
  /// IMPLEMENTED: `azkar` (Hisn al-Muslim, bundled, with audio).
  static const String duas = '/api/duas';

  /// NEW — `duas`.
  static const String duaCategories = '/api/duas/categories';

  /// NEW — `duas`: dua of the moment.
  static const String duaRandom = '/api/duas/random';

  /// NEW — `duas`.
  static const String duaSearch = '/api/duas/search';

  /// NEW — `duas`.
  static String duaCategory(String category) =>
      '/api/duas/category/${_key(category)}';

  /// NEW — `duas`.
  static String duaById(int id) => '/api/duas/$id';

  // ── 99 Names of Allah ────────────────────────────────────────────────────

  /// NEW — `asma_ul_husna`.
  static const String asmaUlHusna = '/api/asma-ul-husna';

  /// NEW — `asma_ul_husna`.
  static String asmaUlHusnaName(int number) => '/api/asma-ul-husna/$number';

  /// NEW — `asma_ul_husna`: name of the moment.
  static const String asmaUlHusnaRandom = '/api/asma-ul-husna/random';

  /// NEW — `asma_ul_husna`.
  static const String asmaUlHusnaSearch = '/api/asma-ul-husna/search';

  /// NEW — `asma_ul_husna`: the names for a weekday (1 = Monday … 7 = Sunday).
  static String asmaUlHusnaDaily(int day) => '/api/asma-ul-husna/daily/$day';

  // ── Islamic names ────────────────────────────────────────────────────────

  /// NEW — `islamic_names`: paginated, filtered by gender and origin.
  static const String names = '/api/names';

  /// NEW — `islamic_names`.
  static const String namesSearch = '/api/names/search';

  /// NEW — `islamic_names`.
  static const String namesRandom = '/api/names/random';

  /// NEW — `islamic_names`.
  static String nameById(int id) => '/api/names/$id';

  // ── Zakat ────────────────────────────────────────────────────────────────

  /// NEW — `zakat`: the educational guide.
  static const String zakatInfo = '/api/zakat/info';

  /// NEW — `zakat`: live gold and silver prices.
  static const String zakatPrices = '/api/zakat/prices';

  /// NEW — `zakat`: nisab thresholds.
  static const String zakatNisab = '/api/zakat/nisab';

  /// NEW — `zakat`: POST, zakat on wealth.
  static const String zakatCalculate = '/api/zakat/calculate';

  /// NEW — `zakat`: POST, agricultural zakat (Ushr).
  static const String zakatAgriculture = '/api/zakat/agriculture';

  // ── Moon ─────────────────────────────────────────────────────────────────

  /// NEW — `islamic_calendar`: moon phase, illumination and crescent.
  static const String moon = '/api/moon';

  /// NEW — `islamic_calendar`: upcoming new moons.
  static const String moonPhases = '/api/moon/phases';

  /// NEW — `islamic_calendar`: real month lengths of a Hijri year.
  static const String moonMonths = '/api/moon/months';

  /// NEW — `islamic_calendar`: astronomical Gregorian → Hijri.
  static const String moonHijri = '/api/moon/hijri';

  /// NEW — `islamic_calendar`: astronomical Hijri → Gregorian.
  static const String moonGregorian = '/api/moon/gregorian';

  // ── API key & service ────────────────────────────────────────────────────

  /// NEW — `ummah_api_status`: request counts; needs an API key, so it is
  /// shown only when one is configured (`--dart-define=UMMAH_API_KEY=…`).
  static const String usage = '/api/usage';

  /// NEW — `ummah_api_status`: service health.
  static const String health = '/api/health';

  /// NEW — `ummah_api_status`: rate-limit tiers.
  static const String limits = '/api/limits';

  /// Letters, digits and underscores only, at most 40 of them: the keys the
  /// API takes (`ibn_kathir`, `bukhari`, `after_prayer`, `all`).
  static bool isSafeKey(String key) =>
      key.isNotEmpty && key.length <= 40 && _safeKey.hasMatch(key);

  static final RegExp _safeKey = RegExp(r'^[A-Za-z0-9_]+$');
  static final RegExp _safeHadithNumber = RegExp(r'^[0-9]{1,6}(\.[0-9]{1,3})?$');

  static String _key(String key) {
    if (!isSafeKey(key)) {
      throw ArgumentError.value(key, 'key', 'Not an UmmahAPI key');
    }
    return key;
  }

  static String _hadithNumber(String number) {
    if (!_safeHadithNumber.hasMatch(number)) {
      throw ArgumentError.value(number, 'number', 'Not a hadith number');
    }
    return number;
  }
}
