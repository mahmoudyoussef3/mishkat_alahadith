import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/agriculture_zakat.dart';
import '../entities/metal_prices.dart';
import '../entities/nisab_thresholds.dart';
import '../entities/zakat_calculation.dart';
import '../entities/zakat_calculation_input.dart';
import '../entities/zakat_info.dart';

abstract class ZakatRepo {
  /// The educational guide.
  Future<ApiResult<ZakatInfo>> getInfo();

  /// Today's gold and silver prices in [currency].
  Future<ApiResult<MetalPrices>> getPrices(String currency);

  /// The nisab in [currency], with the live prices or the ones given.
  Future<ApiResult<NisabThresholds>> getNisab(
    String currency, {
    double? goldPricePerGram,
    double? silverPricePerGram,
  });

  Future<ApiResult<ZakatCalculation>> calculate(ZakatCalculationInput input);

  Future<ApiResult<AgricultureZakat>> calculateAgriculture({
    required double value,
    required WaterSource waterSource,
  });

  /// The currency last chosen, or [ZakatCurrencies.defaultCode].
  Future<ApiResult<String>> getPreferredCurrency();

  Future<ApiResult<void>> savePreferredCurrency(String code);
}
