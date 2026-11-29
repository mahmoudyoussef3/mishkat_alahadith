import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/islamic_name.dart';
import '../repos/islamic_names_repo.dart';

/// A name suggested at random, for a boy, a girl or either.
class GetRandomIslamicNameUseCase {
  final IslamicNamesRepo _repo;

  const GetRandomIslamicNameUseCase(this._repo);

  /// [NameGender.unisex] is not a filter the API takes; it picks from all.
  Future<ApiResult<IslamicName>> call({NameGender? gender}) =>
      _repo.getRandomName(gender: gender == NameGender.unisex ? null : gender);
}
