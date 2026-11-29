import 'package:mishkat_almasabih/core/networking/ummah_api/ummah_api_client.dart';
import 'package:mishkat_almasabih/core/networking/ummah_api/ummah_api_endpoints.dart';

/// UmmahAPI's Quran, Word-by-Word, Mutashabihat and Tafsir services, one
/// method per endpoint. Each returns the answer's raw `data`, which the
/// repositories read and keep on the device.
///
/// Numbers are checked before they are sent: an out-of-range surah would
/// cost a request only to be refused.
class QuranHubRemoteDataSource {
  final UmmahApiClient _client;

  QuranHubRemoteDataSource(this._client);

  // ── Quran ──────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> info() =>
      _client.getData(UmmahApiEndpoints.quranInfo);

  Future<Map<String, dynamic>> surahs() =>
      _client.getData(UmmahApiEndpoints.quranSurahs);

  Future<Map<String, dynamic>> surah(
    int number, {
    required String script,
    required String translation,
    int? reciterId,
  }) => _client.getData(
    UmmahApiEndpoints.quranSurah(_surah(number)),
    query: {
      'script': _key(script),
      'translation': _key(translation),
      'reciter': reciterId,
    },
  );

  Future<Map<String, dynamic>> ayah(
    int surah,
    int ayah, {
    required String script,
  }) => _client.getData(
    UmmahApiEndpoints.quranAyah(_surah(surah), _ayah(ayah)),
    query: {'script': _key(script)},
  );

  Future<Map<String, dynamic>> random() =>
      _client.getData(UmmahApiEndpoints.quranRandom);

  /// [translation] is a translation key or `all`.
  Future<Map<String, dynamic>> search(
    String query, {
    required String translation,
    required int limit,
  }) => _client.getData(
    UmmahApiEndpoints.quranSearch,
    query: {
      'q': query,
      'translation': _key(translation),
      'limit': limit.clamp(1, 50),
    },
  );

  Future<Map<String, dynamic>> juz(int number) =>
      _client.getData(UmmahApiEndpoints.quranJuz(_inRange(number, 30, 'juz')));

  Future<Map<String, dynamic>> page(int number) => _client.getData(
    UmmahApiEndpoints.quranPage(_inRange(number, 604, 'page')),
  );

  Future<Map<String, dynamic>> reciters() =>
      _client.getData(UmmahApiEndpoints.quranReciters);

  Future<Map<String, dynamic>> surahAudio(int surah, {int? reciterId}) =>
      _client.getData(
        UmmahApiEndpoints.quranSurahAudio(_surah(surah)),
        query: {'reciter': reciterId},
      );

  Future<Map<String, dynamic>> ayahAudio(int surah, int ayah) =>
      _client.getData(
        UmmahApiEndpoints.quranAyahAudio(_surah(surah), _ayah(ayah)),
      );

  // ── Word by word ───────────────────────────────────────────────────────

  Future<Map<String, dynamic>> ayahWords(int surah, int ayah) =>
      _client.getData(
        UmmahApiEndpoints.quranAyahWords(_surah(surah), _ayah(ayah)),
      );

  Future<Map<String, dynamic>> surahWords(int surah) =>
      _client.getData(UmmahApiEndpoints.quranSurahWords(_surah(surah)));

  // ── Mutashabihat ───────────────────────────────────────────────────────

  Future<Map<String, dynamic>> mutashabihatInfo() =>
      _client.getData(UmmahApiEndpoints.mutashabihatInfo);

  Future<Map<String, dynamic>> mutashabihatRandom() =>
      _client.getData(UmmahApiEndpoints.mutashabihatRandom);

  Future<Map<String, dynamic>> mutashabihatOfSurah(
    int surah, {
    required int page,
    required int limit,
  }) => _client.getData(
    UmmahApiEndpoints.mutashabihatOfSurah(_surah(surah)),
    query: {'page': page < 1 ? 1 : page, 'limit': limit.clamp(1, 50)},
  );

  /// Answers 404 when no similar verse is known.
  Future<Map<String, dynamic>> mutashabihatOfAyah(int surah, int ayah) =>
      _client.getData(
        UmmahApiEndpoints.mutashabihatOfAyah(_surah(surah), _ayah(ayah)),
      );

  // ── Tafsir ─────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> tafsirSources() =>
      _client.getData(UmmahApiEndpoints.tafsirSources);

  /// [source] is a tafsir key or `all`.
  Future<Map<String, dynamic>> ayahTafsir(String source, int surah, int ayah) =>
      _client.getData(
        UmmahApiEndpoints.tafsirOfAyah(source, _surah(surah), _ayah(ayah)),
      );

  Future<Map<String, dynamic>> surahTafsir(String source, int surah) =>
      _client.getData(UmmahApiEndpoints.tafsirOfSurah(source, _surah(surah)));

  // ── checks ─────────────────────────────────────────────────────────────

  static int _surah(int number) => _inRange(number, 114, 'surah');

  static int _ayah(int number) => _inRange(number, 286, 'ayah');

  static int _inRange(int value, int max, String name) {
    if (value < 1 || value > max) {
      throw ArgumentError.value(value, name, 'Out of range 1–$max');
    }
    return value;
  }

  static String _key(String key) {
    if (!UmmahApiEndpoints.isSafeKey(key)) {
      throw ArgumentError.value(key, 'key', 'Not an UmmahAPI key');
    }
    return key;
  }
}
