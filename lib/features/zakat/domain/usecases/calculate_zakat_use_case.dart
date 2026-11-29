import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/zakat_calculation.dart';
import '../entities/zakat_calculation_input.dart';
import '../repos/zakat_repo.dart';

/// The zakat due on wealth.
class CalculateZakatUseCase {
  final ZakatRepo _repo;

  const CalculateZakatUseCase(this._repo);

  /// An invalid [input] is refused as the API would refuse it, with a 400,
  /// without being sent.
  Future<ApiResult<ZakatCalculation>> call(ZakatCalculationInput input) async {
    if (!input.isValid) {
      return const ApiResult.failure(
        ServerFailure(FailureMessages.server, 400),
      );
    }
    return _repo.calculate(input);
  }
}
