import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/islamic_name.dart';
import '../entities/names_page.dart';
import '../repos/islamic_names_repo.dart';

/// A page of the names list, filtered by gender and origin.
class GetIslamicNamesUseCase {
  /// Names per page on the list screen.
  static const int pageSize = 40;

  final IslamicNamesRepo _repo;

  const GetIslamicNamesUseCase(this._repo);

  /// [NameGender.unisex] is not a filter the API takes; it lists every name.
  Future<ApiResult<NamesPage>> call({
    NameGender? gender,
    String? origin,
    int page = 1,
  }) => _repo.getNames(
    gender: gender == NameGender.unisex ? null : gender,
    origin: origin,
    page: page,
    limit: pageSize,
  );
}
