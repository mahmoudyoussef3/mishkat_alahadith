import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/core/networking/ummah_api/ummah_api_fetcher.dart';

import '../../domain/entities/asma_daily_names.dart';
import '../../domain/entities/asma_name_detail.dart';
import '../../domain/entities/asma_random_name.dart';
import '../../domain/entities/asma_search_results.dart';
import '../../domain/entities/asma_ul_husna.dart';
import '../../domain/repos/asma_ul_husna_repo.dart';
import '../datasources/asma_ul_husna_remote_datasource.dart';
import '../mappers/asma_mappers.dart';
import '../models/asma_daily_names_model.dart';
import '../models/asma_name_detail_model.dart';
import '../models/asma_random_name_model.dart';
import '../models/asma_search_results_model.dart';
import '../models/asma_ul_husna_model.dart';

/// [AsmaUlHusnaRepo] over UmmahAPI. The names, each name and each day's
/// names never change and are kept for 30 days; the random name is always
/// fresh; a search asks first and falls back to the last answer offline.
class AsmaUlHusnaRepoImpl implements AsmaUlHusnaRepo {
  static const Duration fixedMaxAge = Duration(days: 30);

  final AsmaUlHusnaRemoteDataSource _remote;
  final UmmahApiFetcher _fetcher;

  AsmaUlHusnaRepoImpl(this._remote, this._fetcher);

  @override
  Future<ApiResult<AsmaUlHusna>> getAllNames() => _fetcher.fetch(
    cacheKey: 'asma/all',
    request: _remote.getAllNames,
    parse: (json) => AsmaUlHusnaModel.fromJson(json).toEntity(),
    maxAge: fixedMaxAge,
  );

  @override
  Future<ApiResult<AsmaNameDetail>> getName(int number) => _fetcher.fetch(
    cacheKey: 'asma/name/$number',
    request: () => _remote.getName(number),
    parse: (json) => AsmaNameDetailModel.fromJson(json).toEntity(),
    maxAge: fixedMaxAge,
  );

  @override
  Future<ApiResult<AsmaRandomName>> getRandomName() => _fetcher.fetch(
    cacheKey: 'asma/random',
    request: _remote.getRandomName,
    parse: (json) => AsmaRandomNameModel.fromJson(json).toEntity(),
    policy: UmmahCachePolicy.networkOnly,
  );

  @override
  Future<ApiResult<AsmaSearchResults>> searchNames(String query) {
    final q = query.trim();
    return _fetcher.fetch(
      // Percent-encoded so the key stays plain ASCII for the device cache.
      cacheKey: 'asma/search/${Uri.encodeQueryComponent(q.toLowerCase())}',
      request: () => _remote.searchNames(q),
      parse: (json) => AsmaSearchResultsModel.fromJson(json).toEntity(),
      policy: UmmahCachePolicy.networkFirst,
    );
  }

  @override
  Future<ApiResult<AsmaDailyNames>> getDailyNames(int day) => _fetcher.fetch(
    cacheKey: 'asma/daily/$day',
    request: () => _remote.getDailyNames(day),
    parse: (json) => AsmaDailyNamesModel.fromJson(json, day: day).toEntity(),
    maxAge: fixedMaxAge,
  );
}
