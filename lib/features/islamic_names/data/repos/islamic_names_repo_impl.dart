import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/core/networking/ummah_api/ummah_api_fetcher.dart';

import '../../domain/entities/islamic_name.dart';
import '../../domain/entities/names_page.dart';
import '../../domain/repos/islamic_names_repo.dart';
import '../datasources/islamic_names_remote_datasource.dart';
import '../mappers/islamic_name_mapper.dart';
import '../models/islamic_name_model.dart';
import '../models/names_page_model.dart';

class IslamicNamesRepoImpl implements IslamicNamesRepo {
  final IslamicNamesRemoteDataSource _remote;
  final UmmahApiFetcher _fetcher;

  IslamicNamesRepoImpl(this._remote, this._fetcher);

  @override
  Future<ApiResult<NamesPage>> getNames({
    NameGender? gender,
    String? origin,
    int page = 1,
    int limit = 40,
  }) {
    final genderKey = _genderKey(gender);
    final originKey = origin?.trim().toLowerCase();
    return _fetcher.fetch(
      cacheKey:
          'names/list/g=${genderKey ?? 'any'}/o=${originKey ?? 'any'}'
          '/p=$page/l=$limit',
      request:
          () => _remote.getNames(
            gender: genderKey,
            origin: origin,
            page: page,
            limit: limit,
          ),
      parse: (json) => NamesPageModel.fromJson(json).toEntity(),
    );
  }

  @override
  Future<ApiResult<NamesSearchResult>> searchNames(
    String query, {
    int limit = 50,
  }) {
    final trimmed = query.trim();
    return _fetcher.fetch(
      cacheKey: 'names/search/${trimmed.toLowerCase()}/l=$limit',
      request: () => _remote.searchNames(trimmed, limit: limit),
      parse: (json) => NamesSearchModel.fromJson(json).toEntity(),
      policy: UmmahCachePolicy.networkFirst,
    );
  }

  @override
  Future<ApiResult<IslamicName>> getRandomName({NameGender? gender}) {
    final genderKey = _genderKey(gender);
    return _fetcher.fetch(
      cacheKey: 'names/random/g=${genderKey ?? 'any'}',
      request: () => _remote.getRandomName(gender: genderKey),
      parse: (json) => IslamicNameModel.fromJson(json).toEntity(),
      policy: UmmahCachePolicy.networkOnly,
    );
  }

  @override
  Future<ApiResult<IslamicName>> getName(int id) => _fetcher.fetch(
    cacheKey: 'names/id/$id',
    request: () => _remote.getName(id),
    parse: (json) => IslamicNameModel.fromJson(json).toEntity(),
  );

  /// The API's gender filter; it has none for unisex names.
  static String? _genderKey(NameGender? gender) => switch (gender) {
    NameGender.male => 'male',
    NameGender.female => 'female',
    NameGender.unisex || null => null,
  };
}
