import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/core/networking/ummah_api/ummah_api_fetcher.dart';

import '../../domain/entities/hub_audio.dart';
import '../../domain/entities/hub_catalog.dart';
import '../../domain/entities/hub_reading.dart';
import '../../domain/repos/quran_hub_repos.dart';
import '../datasources/quran_hub_cloud_datasource.dart';
import '../mappers/quran_hub_mappers.dart';

/// [QuranHubRepo] over AlQuran Cloud text and Qurani.ai audio. Responses
/// are kept on the device for offline use.
class QuranHubRepoImpl implements QuranHubRepo {
  static const Duration _fixed = Duration(days: 90);
  static const Duration _catalog = Duration(days: 14);

  final QuranHubCloudDataSource _remote;
  // The shared fetcher only handles local caching and error mapping.
  final UmmahApiFetcher _fetcher;

  QuranHubRepoImpl(this._remote, this._fetcher);

  @override
  Future<ApiResult<QuranLibraryInfo>> getLibraryInfo() => _fetcher.fetch(
    cacheKey: 'qurani-audio/info',
    request: _remote.info,
    parse: QuranHubParsers.info,
    maxAge: _catalog,
  );

  @override
  Future<ApiResult<List<HubSurah>>> getSurahs() => _fetcher.fetch(
    cacheKey: 'alquran-cloud/surahs',
    request: _remote.surahs,
    parse: QuranHubParsers.surahs,
    maxAge: _fixed,
  );

  @override
  Future<ApiResult<List<HubReciter>>> getReciters() => _fetcher.fetch(
    cacheKey: 'qurani-audio/reciters',
    request: _remote.reciters,
    parse: QuranHubParsers.reciters,
    maxAge: _catalog,
  );

  @override
  Future<ApiResult<SurahReading>> getSurahReading(
    int surah, {
    required QuranScript script,
    int? reciterId,
  }) => _fetcher.fetch(
    cacheKey:
        reciterId == null
            ? 'alquran-cloud/surah/$surah?s=${script.key}&r=0'
            : 'qurani-audio/reading/$surah?s=${script.key}&r=$reciterId',
    request:
        () => _remote.surah(surah, script: script.key, reciterId: reciterId),
    parse:
        (json) => QuranHubParsers.surahReading(
          json,
          script: script,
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
    cacheKey: 'alquran-cloud/ayah/$surah/$ayah?s=${script.key}',
    request: () => _remote.ayah(surah, ayah, script: script.key),
    parse: QuranHubParsers.ayahDetail,
    maxAge: _fixed,
  );

  @override
  Future<ApiResult<JuzReading>> getJuz(int juz) => _fetcher.fetch(
    cacheKey: 'alquran-cloud/juz/$juz',
    request: () => _remote.juz(juz),
    parse: QuranHubParsers.juz,
    maxAge: _fixed,
  );

  @override
  Future<ApiResult<MushafPageWords>> getMushafPage(int page) => _fetcher.fetch(
    cacheKey: 'alquran-cloud/page/$page',
    request: () => _remote.page(page),
    parse: QuranHubParsers.page,
    maxAge: _fixed,
  );

  @override
  Future<ApiResult<SurahAudio>> getSurahAudio(int surah, int reciterId) =>
      _fetcher.fetch(
        cacheKey: 'qurani-audio/surah/$surah?r=$reciterId',
        request: () => _remote.surahAudio(surah, reciterId: reciterId),
        parse: QuranHubParsers.surahAudio,
        maxAge: _catalog,
      );

  @override
  Future<ApiResult<SurahRecitations>> getSurahRecitations(int surah) =>
      _fetcher.fetch(
        cacheKey: 'qurani-audio/surah/$surah',
        request: () => _remote.surahAudio(surah),
        parse: QuranHubParsers.surahRecitations,
        maxAge: _catalog,
      );

  @override
  Future<ApiResult<List<ReciterAyahAudio>>> getAyahRecitations(
    int surah,
    int ayah,
  ) => _fetcher.fetch(
    cacheKey: 'qurani-audio/ayah/$surah/$ayah',
    request: () => _remote.ayahAudio(surah, ayah),
    parse: QuranHubParsers.ayahRecitations,
    maxAge: _catalog,
  );
}
