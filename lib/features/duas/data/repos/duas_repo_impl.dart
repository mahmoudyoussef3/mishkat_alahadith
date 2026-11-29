import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/core/networking/ummah_api/json_read.dart';
import 'package:mishkat_almasabih/core/networking/ummah_api/ummah_api_fetcher.dart';

import '../../domain/entities/dua_category.dart';
import '../../domain/entities/dua_category_duas.dart';
import '../../domain/entities/dua_collection.dart';
import '../../domain/entities/dua_detail.dart';
import '../../domain/entities/dua_search_results.dart';
import '../../domain/repos/duas_repo.dart';
import '../datasources/duas_remote_datasource.dart';
import '../mappers/dua_mappers.dart';
import '../models/dua_category_duas_model.dart';
import '../models/dua_category_model.dart';
import '../models/dua_collection_model.dart';
import '../models/dua_detail_model.dart';
import '../models/dua_search_results_model.dart';

/// [DuasRepo] over UmmahAPI. The lists are fixed and kept for 30 days; the
/// random dua is always fresh; a search asks first and falls back to the
/// last answer offline.
class DuasRepoImpl implements DuasRepo {
  static const Duration listMaxAge = Duration(days: 30);

  final DuasRemoteDataSource _remote;
  final UmmahApiFetcher _fetcher;

  DuasRepoImpl(this._remote, this._fetcher);

  @override
  Future<ApiResult<DuaCollection>> getAllDuas() => _fetcher.fetch(
    cacheKey: 'duas/all',
    request: _remote.getAllDuas,
    parse: (json) => DuaCollectionModel.fromJson(json).toEntity(),
    maxAge: listMaxAge,
  );

  @override
  Future<ApiResult<List<DuaCategory>>> getCategories() => _fetcher.fetch(
    cacheKey: 'duas/categories',
    request: _remote.getCategories,
    parse:
        (json) => [
          for (final category in json.objects('categories'))
            DuaCategoryModel.fromJson(category).toEntity(),
        ],
    maxAge: listMaxAge,
  );

  @override
  Future<ApiResult<DuaDetail>> getRandomDua() => _fetcher.fetch(
    cacheKey: 'duas/random',
    request: _remote.getRandomDua,
    parse: (json) => DuaDetailModel.fromJson(json).toEntity(),
    policy: UmmahCachePolicy.networkOnly,
  );

  @override
  Future<ApiResult<DuaSearchResults>> searchDuas(String query) {
    final q = query.trim();
    return _fetcher.fetch(
      // Percent-encoded so the key stays plain ASCII for the device cache.
      cacheKey: 'duas/search/${Uri.encodeQueryComponent(q.toLowerCase())}',
      request: () => _remote.searchDuas(q),
      parse: (json) => DuaSearchResultsModel.fromJson(json).toEntity(),
      policy: UmmahCachePolicy.networkFirst,
    );
  }

  @override
  Future<ApiResult<DuaCategoryDuas>> getCategoryDuas(String categoryId) async {
    final result = await _fetcher.fetch(
      cacheKey: 'duas/category/$categoryId',
      request: () => _remote.getCategoryDuas(categoryId),
      parse: (json) => DuaCategoryDuasModel.fromJson(json).toEntity(),
      maxAge: listMaxAge,
    );
    // The service answers 404 for a category it does not know.
    return switch (result) {
      ApiFailure(failure: ServerFailure(statusCode: 404)) => ApiResult.success(
        DuaCategoryDuas.empty(categoryId),
      ),
      _ => result,
    };
  }

  @override
  Future<ApiResult<DuaDetail?>> getDua(int id) async {
    final result = await _fetcher.fetch<DuaDetail?>(
      cacheKey: 'duas/dua/$id',
      request: () => _remote.getDua(id),
      parse: (json) => DuaDetailModel.fromJson(json).toEntity(),
      maxAge: listMaxAge,
    );
    // The service answers 404 for an id it has no dua under.
    return switch (result) {
      ApiFailure(failure: ServerFailure(statusCode: 404)) =>
        const ApiResult.success(null),
      _ => result,
    };
  }
}
