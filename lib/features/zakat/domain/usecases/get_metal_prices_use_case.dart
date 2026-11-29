import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/metal_prices.dart';
import '../repos/zakat_repo.dart';

class GetMetalPricesUseCase {
  final ZakatRepo _repo;

  const GetMetalPricesUseCase(this._repo);

  Future<ApiResult<MetalPrices>> call(String currency) =>
      _repo.getPrices(currency);
}
