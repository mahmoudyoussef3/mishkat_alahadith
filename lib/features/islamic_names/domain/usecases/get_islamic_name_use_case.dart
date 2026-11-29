import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/islamic_name.dart';
import '../repos/islamic_names_repo.dart';

/// One name in full, by its number.
class GetIslamicNameUseCase {
  final IslamicNamesRepo _repo;

  const GetIslamicNameUseCase(this._repo);

  Future<ApiResult<IslamicName>> call(int id) => _repo.getName(id);
}
