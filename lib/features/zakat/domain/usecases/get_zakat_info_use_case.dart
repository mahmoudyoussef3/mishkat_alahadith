import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/zakat_info.dart';
import '../repos/zakat_repo.dart';

class GetZakatInfoUseCase {
  final ZakatRepo _repo;

  const GetZakatInfoUseCase(this._repo);

  Future<ApiResult<ZakatInfo>> call() => _repo.getInfo();
}
