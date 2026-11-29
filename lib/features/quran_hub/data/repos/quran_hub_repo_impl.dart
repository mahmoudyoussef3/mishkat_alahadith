import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/core/networking/ummah_api/ummah_api_fetcher.dart';

import '../../domain/entities/hub_audio.dart';
import '../../domain/entities/hub_catalog.dart';
import '../../domain/entities/hub_reading.dart';
import '../../domain/repos/quran_hub_repos.dart';
import '../datasources/quran_hub_remote_datasource.dart';
import '../mappers/quran_hub_mappers.dart';

/// [QuranHubRepo] over UmmahAPI. The Quran's text, words and audio links
/// never change, so they are kept for long and read from the device first;
/// only the random ayah is always fresh.
class QuranHubRepoImpl implements QuranHubRepo {
  static const Duration _fixed = Duration(days: 90);
  static const Duration _catalog = Duration(days: 14);

  final QuranHubRemoteDataSource _remote;
  final UmmahApiFetcher _fetcher;

  QuranHubRepoImpl(this._remote, this._fetcher);

  @override
  Future<ApiResult<QuranLibraryInfo>> getLibraryInfo() => _fetcher.fetch(
    cacheKey: 'quran/info',
    request: _remote.info,
    parse: QuranHubParsers.info,
    maxAge: _catalog,
  );

  @override
  Future<ApiResult<List<HubSurah>>> getSurahs() => _fetcher.fetch(
    cacheKey: 'quran/surahs',
    request: _remote.surahs,
    parse: QuranHubParsers.surahs,
    maxAge: _fixed,
  );

  @override
  Future<ApiResult<List<HubReciter>>> getReciters() => _fetcher.fetch(
    cacheKey: 'quran/reciters',
    request: _remote.reciters,
    parse: QuranHubParsers.reciters,
    maxAge: _catalog,
  );

  @override
  Future<ApiResult<SurahReading>> getSurahReading(
    int surah, {
    required QuranScript script,
    required QuranTranslation translation,
    int? reciterId,
  }) => _fetcher.fetch(
    cacheKey:
        'quran/surah/$surah?s=${script.key}&t=${translation.key}&r=${reciterId ?? 0}',
    request:
        () => _remote.surah(
          surah,
          script: script.key,
          translation: translation.key,
          reciterId: reciterId,
        ),
    parse:
        (json) => QuranHubParsers.surahReading(
          json,
          script: script,
          translation: translation,
          reciterId: reciterId,
        ),
    maxAge: _fixed,
  );

  @override
  Future<ApiResult<AyahDetail>> getAyahDetail(
    int surah,
    int ayah, {
    required QuranScript script,
  }) => _fetcher.fetch(
    cacheKey: 'quran/ayah/$surah/$ayah?s=${script.key}',
    request: () => _remote.ayah(surah, ayah, script: script.key),
    parse: QuranHubParsers.ayahDetail,
    maxAge: _fixed,
  );

  @override
  Future<ApiResult<FeaturedAyah>> getRandomAyah() => _fetcher.fetch(
    cacheKey: 'quran/random',
    request: _remote.random,
    parse: QuranHubParsers.featured,
    // Kept only to show something offline: each visit asks for a new one.
    policy: UmmahCachePolicy.networkFirst,
  );

  @override
  Future<ApiResult<HubSearchResults>> search(
    String query, {
    QuranTranslation? translation,
    int limit = 50,
  }) {
    final key = translation?.key ?? 'all';
    return _fetcher.fetch(
      cacheKey: 'quran/search?q=${query.toLowerCase()}&t=$key&l=$limit',
      request: () => _remote.search(query, translation: key, limit: limit),
      parse: QuranHubParsers.search,
      policy: UmmahCachePolicy.networkFirst,
    );
  }

  @override
  Future<ApiResult<JuzReading>> getJuz(int juz) => _fetcher.fetch(
    cacheKey: 'quran/juz/$juz',
    request: () => _remote.juz(juz),
    parse: QuranHubParsers.juz,
    maxAge: _fixed,
  );

  @override
  Future<ApiResult<MushafPageWords>> getMushafPage(int page) => _fetcher.fetch(
    cacheKey: 'quran/page/$page',
    request: () => _remote.page(page),
    parse: QuranHubParsers.page,
    maxAge: _fixed,
  );

  @override
  Future<ApiResult<AyahWords>> getAyahWords(int surah, int ayah) =>
      _fetcher.fetch(
        cacheKey: 'quran/words/$surah/$ayah',
        request: () => _remote.ayahWords(surah, ayah),
        parse: QuranHubParsers.ayahWords,
        maxAge: _fixed,
      );

  @override
  Future<ApiResult<SurahWords>> getSurahWords(int surah) => _fetcher.fetch(
    cacheKey: 'quran/words/$surah',
    request: () => _remote.surahWords(surah),
    parse: QuranHubParsers.surahWords,
    maxAge: _fixed,
  );

  @override
  Future<ApiResult<SurahAudio>> getSurahAudio(int surah, int reciterId) =>
      _fetcher.fetch(
        cacheKey: 'quran/audio/$surah?r=$reciterId',
        request: () => _remote.surahAudio(surah, reciterId: reciterId),
        parse: QuranHubParsers.surahAudio,
        maxAge: _catalog,
      );

  @override
  Future<ApiResult<SurahRecitations>> getSurahRecitations(int surah) =>
      _fetcher.fetch(
        cacheKey: 'quran/audio/$surah',
        request: () => _remote.surahAudio(surah),
        parse: QuranHubParsers.surahRecitations,
        maxAge: _catalog,
      );

  @override
  Future<ApiResult<List<ReciterAyahAudio>>> getAyahRecitations(
    int surah,
    int ayah,
  ) => _fetcher.fetch(
    cacheKey: 'quran/audio/$surah/$ayah',
    request: () => _remote.ayahAudio(surah, ayah),
    parse: QuranHubParsers.ayahRecitations,
    maxAge: _catalog,
  );
}
