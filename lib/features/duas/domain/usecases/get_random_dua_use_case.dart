import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/dua_detail.dart';
import '../repos/duas_repo.dart';

/// The dua of the moment.
class GetRandomDuaUseCase {
  final DuasRepo _repo;

  GetRandomDuaUseCase(this._repo);

  Future<ApiResult<DuaDetail>> call() => _repo.getRandomDua();
}
