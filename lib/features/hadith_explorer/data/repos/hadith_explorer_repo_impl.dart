import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/core/networking/ummah_api/ummah_api_fetcher.dart';

import '../../domain/entities/hadith_collections_overview.dart';
import '../../domain/entities/hadith_page.dart';
import '../../domain/entities/hadith_search_result.dart';
import '../../domain/entities/ummah_hadith.dart';
import '../../domain/repos/hadith_explorer_repo.dart';
import '../datasources/hadith_explorer_remote_datasource.dart';
import '../mappers/hadith_explorer_mappers.dart';
import '../models/hadith_collection_model.dart';
import '../models/hadith_page_model.dart';
import '../models/hadith_search_model.dart';
import '../models/ummah_hadith_model.dart';

/// [HadithExplorerRepo] over UmmahAPI, through [UmmahApiFetcher].
///
/// The list of collections is kept a week; pages and single hadiths, whose
/// texts do not change, a month. Random picks are never kept. Searches ask
/// first and fall back to the last answer for the same query offline.
class HadithExplorerRepoImpl implements HadithExplorerRepo {
  static const String _prefix = 'hadith_explorer';
  static const Duration collectionsMaxAge = Duration(days: 7);
  static const Duration textsMaxAge = Duration(days: 30);

  /// Hive keys are ASCII and at most 255 characters: a search whose key
  /// would be longer is not kept.
  static const int maxCacheKeyLength = 200;

  final HadithExplorerRemoteDataSource _remote;
  final UmmahApiFetcher _fetcher;

  HadithExplorerRepoImpl(this._remote, this._fetcher);

  @override
  Future<ApiResult<HadithCollectionsOverview>> getCollections() =>
      _fetcher.fetch(
        cacheKey: '$_prefix/collections',
        request: _remote.getCollections,
        parse: (json) => HadithCollectionsModel.fromJson(json).toEntity(),
        maxAge: collectionsMaxAge,
      );

  @override
  Future<ApiResult<UmmahHadith>> getRandomHadith({String? collection}) =>
      _fetcher.fetch(
        cacheKey: '$_prefix/random/${collection ?? 'all'}',
        request: () => _remote.getRandom(collection: collection),
        parse: (json) => UmmahHadithModel.fromJson(json).toEntity(),
        policy: UmmahCachePolicy.networkOnly,
      );

  @override
  Future<ApiResult<HadithSearchResult>> searchHadiths({
    required String query,
    String? collection,
    required int limit,
  }) {
    final scope = collection ?? 'all';
    final key = _searchKey(query, scope, limit);
    return _fetcher.fetch(
      cacheKey: key ?? '$_prefix/search/$scope/$limit',
      request:
          () => _remote.search(
            query: query,
            collection: collection,
            limit: limit,
          ),
      parse: (json) => HadithSearchModel.fromJson(json).toEntity(),
      policy:
          key == null
              ? UmmahCachePolicy.networkOnly
              : UmmahCachePolicy.networkFirst,
    );
  }

  /// The key a search is kept under, the query encoded so the key stays
  /// ASCII whatever is typed; null when that is too long, and the search is
  /// then not kept.
  static String? _searchKey(String query, String scope, int limit) {
    final key = '$_prefix/search/$scope/$limit/${Uri.encodeComponent(query)}';
    return key.length > maxCacheKeyLength ? null : key;
  }

  @override
  Future<ApiResult<HadithPage>> getCollectionPage({
    required String collection,
    required int page,
    required int limit,
  }) => _fetcher.fetch(
    cacheKey: '$_prefix/collection/$collection/$page/$limit',
    request:
        () => _remote.getCollectionPage(
          collection: collection,
          page: page,
          limit: limit,
        ),
    parse:
        (json) =>
            HadithPageModel.fromJson(json, requestedPage: page).toEntity(),
    maxAge: textsMaxAge,
  );

  @override
  Future<ApiResult<UmmahHadith?>> getHadith({
    required String collection,
    required String number,
  }) async {
    final result = await _fetcher.fetch<UmmahHadith?>(
      cacheKey: '$_prefix/hadith/$collection/$number',
      request: () => _remote.getHadith(collection: collection, number: number),
      parse: (json) => UmmahHadithModel.fromJson(json).toEntity(),
      maxAge: textsMaxAge,
    );
    return switch (result) {
      // The service answers 404 for a number the collection does not have.
      ApiFailure(failure: ServerFailure(statusCode: 404)) =>
        const ApiResult.success(null),
      _ => result,
    };
  }
}
