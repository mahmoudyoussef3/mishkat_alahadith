import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/dua_collection.dart';
import '../repos/duas_repo.dart';

/// Every dua, to list grouped by category.
class GetDuasCollectionUseCase {
  final DuasRepo _repo;

  GetDuasCollectionUseCase(this._repo);

  Future<ApiResult<DuaCollection>> call() => _repo.getAllDuas();
}
