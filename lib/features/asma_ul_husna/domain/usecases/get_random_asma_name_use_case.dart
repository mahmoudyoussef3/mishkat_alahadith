import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/asma_random_name.dart';
import '../repos/asma_ul_husna_repo.dart';

/// The name of the moment.
class GetRandomAsmaNameUseCase {
  final AsmaUlHusnaRepo _repo;

  GetRandomAsmaNameUseCase(this._repo);

  Future<ApiResult<AsmaRandomName>> call() => _repo.getRandomName();
}
