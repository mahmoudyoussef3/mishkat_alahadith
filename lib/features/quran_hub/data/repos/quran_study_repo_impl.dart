import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/core/networking/ummah_api/ummah_api_fetcher.dart';

import '../../domain/entities/hub_study.dart';
import '../../domain/repos/quran_hub_repos.dart';
import '../datasources/quran_hub_remote_datasource.dart';
import '../mappers/quran_hub_mappers.dart';

/// [QuranStudyRepo] over UmmahAPI's Mutashabihat and Tafsir services.
class QuranStudyRepoImpl implements QuranStudyRepo {
  static const Duration _fixed = Duration(days: 90);

  final QuranHubRemoteDataSource _remote;
  final UmmahApiFetcher _fetcher;

  QuranStudyRepoImpl(this._remote, this._fetcher);

  @override
  Future<ApiResult<MutashabihatOverview>> getMutashabihatOverview() =>
      _fetcher.fetch(
        cacheKey: 'mutashabihat/info',
        request: _remote.mutashabihatInfo,
        parse: QuranHubParsers.mutashabihatOverview,
        maxAge: const Duration(days: 30),
      );

  @override
  Future<ApiResult<MutashabihEntry>> getRandomMutashabih() => _fetcher.fetch(
    cacheKey: 'mutashabihat/random',
    request: _remote.mutashabihatRandom,
    parse: QuranHubParsers.mutashabih,
    policy: UmmahCachePolicy.networkOnly,
  );

  @override
  Future<ApiResult<MutashabihatPage>> getSurahMutashabihat(
    int surah, {
    required int page,
    int limit = 20,
  }) async {
    final result = await _fetcher.fetch(
      cacheKey: 'mutashabihat/$surah?p=$page&l=$limit',
      request:
          () => _remote.mutashabihatOfSurah(surah, page: page, limit: limit),
      parse: QuranHubParsers.mutashabihatPage,
      maxAge: _fixed,
    );
    // A surah with no known similar verses is answered 404.
    if (result case ApiFailure(failure: ServerFailure(statusCode: 404))) {
      return ApiResult.success(
        MutashabihatPage(
          surah: surah,
          surahNameArabic: '',
          total: 0,
          page: 1,
          totalPages: 1,
          entries: const [],
        ),
      );
    }
    return result;
  }

  @override
  Future<ApiResult<MutashabihEntry?>> getAyahMutashabihat(
    int surah,
    int ayah,
  ) async {
    final result = await _fetcher.fetch<MutashabihEntry?>(
      cacheKey: 'mutashabihat/$surah/$ayah',
      request: () => _remote.mutashabihatOfAyah(surah, ayah),
      parse: QuranHubParsers.mutashabih,
      maxAge: _fixed,
    );
    // 404 is how the API says no similar verse is known.
    if (result case ApiFailure(failure: ServerFailure(statusCode: 404))) {
      return const ApiResult.success(null);
    }
    return result;
  }

  @override
  Future<ApiResult<List<TafsirSource>>> getTafsirSources() => _fetcher.fetch(
    cacheKey: 'tafsir/sources',
    request: _remote.tafsirSources,
    parse: QuranHubParsers.tafsirSources,
    maxAge: const Duration(days: 30),
  );

  @override
  Future<ApiResult<List<AyahTafsir>>> getAyahTafsir(
    int surah,
    int ayah, {
    String? sourceKey,
  }) {
    final source = sourceKey ?? 'all';
    return _fetcher.fetch(
      cacheKey: 'tafsir/$source/$surah/$ayah',
      request: () => _remote.ayahTafsir(source, surah, ayah),
      parse: QuranHubParsers.ayahTafsir,
      maxAge: _fixed,
    );
  }

  @override
  Future<ApiResult<SurahTafsir>> getSurahTafsir(int surah, String sourceKey) =>
      _fetcher.fetch(
        cacheKey: 'tafsir/$sourceKey/$surah',
        request: () => _remote.surahTafsir(sourceKey, surah),
        parse: QuranHubParsers.surahTafsir,
        maxAge: _fixed,
      );
}
