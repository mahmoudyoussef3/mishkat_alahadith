import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/dua_category_duas.dart';
import '../repos/duas_repo.dart';

/// The duas of one category, in their listed order.
class GetCategoryDuasUseCase {
  final DuasRepo _repo;

  GetCategoryDuasUseCase(this._repo);

  Future<ApiResult<DuaCategoryDuas>> call(String categoryId) =>
      _repo.getCategoryDuas(categoryId);
}
