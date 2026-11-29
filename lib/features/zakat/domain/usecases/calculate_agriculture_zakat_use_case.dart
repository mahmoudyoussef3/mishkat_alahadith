import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/agriculture_zakat.dart';
import '../repos/zakat_repo.dart';

/// The zakat (Ushr) due on a harvest worth [value].
class CalculateAgricultureZakatUseCase {
  final ZakatRepo _repo;

  const CalculateAgricultureZakatUseCase(this._repo);

  /// A negative or non-finite [value] is refused as the API would refuse
  /// it, with a 400, without being sent.
  Future<ApiResult<AgricultureZakat>> call({
    required double value,
    required WaterSource waterSource,
  }) async {
    if (!value.isFinite || value < 0) {
      return const ApiResult.failure(
        ServerFailure(FailureMessages.server, 400),
      );
    }
    return _repo.calculateAgriculture(value: value, waterSource: waterSource);
  }
}
