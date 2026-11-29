import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/asma_ul_husna.dart';
import '../repos/asma_ul_husna_repo.dart';

/// All 99 names, with the hadith on learning them.
class GetAsmaUlHusnaUseCase {
  final AsmaUlHusnaRepo _repo;

  GetAsmaUlHusnaUseCase(this._repo);

  Future<ApiResult<AsmaUlHusna>> call() => _repo.getAllNames();
}
