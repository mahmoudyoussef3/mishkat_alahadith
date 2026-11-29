import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/asma_name.dart';
import '../entities/asma_name_detail.dart';
import '../repos/asma_ul_husna_repo.dart';

/// One name by its number, held to 1–99 so a step past either end stays on
/// the first or last name.
class GetAsmaNameUseCase {
  final AsmaUlHusnaRepo _repo;

  GetAsmaNameUseCase(this._repo);

  Future<ApiResult<AsmaNameDetail>> call(int number) =>
      _repo.getName(number.clamp(AsmaName.first, AsmaName.last));
}
