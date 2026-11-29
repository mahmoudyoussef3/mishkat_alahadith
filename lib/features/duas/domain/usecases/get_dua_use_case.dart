import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/dua_detail.dart';
import '../repos/duas_repo.dart';

/// One dua by its id; null when there is none with that id.
class GetDuaUseCase {
  final DuasRepo _repo;

  GetDuaUseCase(this._repo);

  Future<ApiResult<DuaDetail?>> call(int id) => _repo.getDua(id);
}
