import 'package:mishkat_almasabih/core/networking/ummah_api/ummah_api_client.dart';
import 'package:mishkat_almasabih/core/networking/ummah_api/ummah_api_endpoints.dart';

/// The hub's UmmahAPI study services.
class QuranHubRemoteDataSource {
  final UmmahApiClient _client;

  QuranHubRemoteDataSource(this._client);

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
}
