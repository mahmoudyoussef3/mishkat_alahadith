import '../../domain/entities/agriculture_zakat.dart';
import '../../domain/entities/metal_prices.dart';
import '../../domain/entities/nisab_thresholds.dart';
import '../../domain/entities/prices_used.dart';
import '../../domain/entities/zakat_calculation.dart';
import '../../domain/entities/zakat_calculation_input.dart';
import '../../domain/entities/zakat_info.dart';
import '../models/agriculture_zakat_model.dart';
import '../models/metal_prices_model.dart';
import '../models/nisab_model.dart';
import '../models/zakat_calculation_model.dart';
import '../models/zakat_info_model.dart';
import '../models/zakat_request_models.dart';

extension ZakatInfoModelMapper on ZakatInfoModel {
  ZakatInfo toEntity() => ZakatInfo(
    definition: definition,
    nisab: NisabGuide(
      goldGrams: goldGrams,
      goldDescription: goldDescription,
      silverGrams: silverGrams,
      silverDescription: silverDescription,
      note: nisabNote,
    ),
    rates: ZakatRates(
      general: rateGeneral,
      agricultureRain: rateAgricultureRain,
      agricultureIrrigated: rateAgricultureIrrigated,
    ),
    conditions: conditions,
    eligibleRecipients: eligibleRecipients,
    zakatableAssets: zakatableAssets,
    nonZakatableAssets: nonZakatableAssets,
    hawl: hawl,
    disclaimer: disclaimer,
    source: source,
  );
}

extension MetalPricesModelMapper on MetalPricesModel {
  MetalPrices toEntity() => MetalPrices(
    currency: currency,
    requestedCurrency: requestedCurrency,
    currencySupported: currencySupported,
    goldPricePerGram: goldPricePerGram,
    silverPricePerGram: silverPricePerGram,
    nisabGoldValue: nisabGoldValue,
    nisabSilverValue: nisabSilverValue,
    nisabGoldGrams: nisabGoldGrams,
    nisabSilverGrams: nisabSilverGrams,
    source: source,
    isFallback: isFallback,
    asOf: _timeOrNull(asOf),
    note: note,
  );
}

extension PricesUsedModelMapper on PricesUsedModel {
  PricesUsed toEntity() => PricesUsed(
    currency: currency,
    goldPricePerGram: goldPricePerGram,
    silverPricePerGram: silverPricePerGram,
    goldFromUser: goldPriceSource == 'user',
    silverFromUser: silverPriceSource == 'user',
    source: source,
    asOf: _timeOrNull(asOf),
    isFallback: isFallback,
  );
}

extension NisabThresholdModelMapper on NisabThresholdModel {
  NisabThreshold toEntity() => NisabThreshold(
    thresholdGrams: thresholdGrams,
    pricePerGram: pricePerGram,
    monetaryValue: monetaryValue,
    note: note,
  );
}

extension NisabModelMapper on NisabModel {
  NisabThresholds toEntity() => NisabThresholds(
    currency: currency,
    gold: gold.toEntity(),
    silver: silver.toEntity(),
    pricesUsed: pricesUsed.toEntity(),
    zakatRate: zakatRate,
  );
}

extension ZakatCalculationModelMapper on ZakatCalculationModel {
  ZakatCalculation toEntity() => ZakatCalculation(
    zakatDue: zakatDue,
    zakatDueFormatted: zakatDueFormatted,
    aboveNisab: aboveNisab,
    nisabStandard:
        nisabStandard == 'silver' ? NisabStandard.silver : NisabStandard.gold,
    nisabValue: nisabValue,
    rate: rate,
    breakdown: ZakatBreakdown(
      cash: breakdown.cash,
      goldValue: breakdown.goldValue,
      silverValue: breakdown.silverValue,
      stocks: breakdown.stocks,
      businessGoods: breakdown.businessGoods,
      otherInvestments: breakdown.otherInvestments,
      grossWealth: breakdown.grossWealth,
      liabilities: breakdown.liabilities,
      netZakatableWealth: breakdown.netZakatableWealth,
    ),
    note: note,
    pricesUsed: pricesUsed?.toEntity(),
    warnings: warnings,
  );
}

extension AgricultureZakatModelMapper on AgricultureZakatModel {
  AgricultureZakat toEntity() => AgricultureZakat(
    value: value,
    waterSource:
        waterSource == 'irrigation' ? WaterSource.irrigation : WaterSource.rain,
    rate: rate,
    zakatDue: zakatDue,
    note: note,
  );
}

extension ZakatCalculationInputMapper on ZakatCalculationInput {
  ZakatCalculationRequestModel toRequest() => ZakatCalculationRequestModel(
    currency: currency,
    nisabStandard: nisabStandard.name,
    cash: cash,
    goldGrams: goldGrams,
    silverGrams: silverGrams,
    stocks: stocks,
    businessGoods: businessGoods,
    otherInvestments: otherInvestments,
    liabilities: liabilities,
    goldPricePerGram: goldPricePerGram,
    silverPricePerGram: silverPricePerGram,
  );
}

extension WaterSourceMapper on WaterSource {
  /// As the API names it.
  String get apiName => switch (this) {
    WaterSource.rain => 'rain',
    WaterSource.irrigation => 'irrigation',
  };
}

DateTime? _timeOrNull(String? text) =>
    text == null ? null : DateTime.tryParse(text);
