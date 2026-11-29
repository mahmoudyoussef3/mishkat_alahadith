import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/dua_category.dart';
import '../repos/duas_repo.dart';

/// The dua categories with their counts.
class GetDuaCategoriesUseCase {
  final DuasRepo _repo;

  GetDuaCategoriesUseCase(this._repo);

  Future<ApiResult<List<DuaCategory>>> call() => _repo.getCategories();
}
