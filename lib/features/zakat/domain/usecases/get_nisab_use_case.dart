import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/nisab_thresholds.dart';
import '../repos/zakat_repo.dart';

class GetNisabUseCase {
  final ZakatRepo _repo;

  const GetNisabUseCase(this._repo);

  Future<ApiResult<NisabThresholds>> call(
    String currency, {
    double? goldPricePerGram,
    double? silverPricePerGram,
  }) => _repo.getNisab(
    currency,
    goldPricePerGram: goldPricePerGram,
    silverPricePerGram: silverPricePerGram,
  );
}
