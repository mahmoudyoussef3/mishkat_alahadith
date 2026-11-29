import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/zakat/domain/entities/agriculture_zakat.dart';
import 'package:mishkat_almasabih/features/zakat/domain/entities/metal_prices.dart';
import 'package:mishkat_almasabih/features/zakat/domain/entities/nisab_thresholds.dart';
import 'package:mishkat_almasabih/features/zakat/domain/entities/prices_used.dart';
import 'package:mishkat_almasabih/features/zakat/domain/entities/zakat_calculation.dart';
import 'package:mishkat_almasabih/features/zakat/domain/entities/zakat_calculation_input.dart';
import 'package:mishkat_almasabih/features/zakat/domain/entities/zakat_info.dart';
import 'package:mishkat_almasabih/features/zakat/domain/repos/zakat_repo.dart';

/// Trimmed from the real `/api/zakat/info` answer.
Map<String, dynamic> zakatInfoJson() => {
  'definition': 'Zakat is the third pillar of Islam.',
  'nisab': {
    'gold': {'grams': 85, 'description': 'Nisab based on 85 grams of gold.'},
    'silver': {
      'grams': 595,
      'description': 'Nisab based on 595 grams of silver.',
    },
    'note': 'Scholars differ on which to use.',
  },
  'rate': {
    'general': '2.5% (1/40) on cash',
    'agriculture_rain': '10% (Ushr) on rain-fed crops',
    'agriculture_irrigated': '5% on irrigated crops',
  },
  'conditions': ['Muslim', 'Sane and adult (Baligh)'],
  'eligible_recipients': ['The poor (Fuqara)', 'The destitute (Masakeen)'],
  'zakatable_assets': ['Cash and bank savings'],
  'non_zakatable_assets': ['Primary home'],
  'hawl': 'The hawl is the lunar year.',
  'disclaimer': 'This calculator provides an estimate.',
  'source': 'Based on the four major Sunni schools.',
};

/// Trimmed from the real `/api/zakat/prices?currency=EGP` answer.
Map<String, dynamic> zakatPricesJson() => {
  'currency': 'EGP',
  'requested_currency': 'EGP',
  'currency_supported': true,
  'gold_price_per_gram': 6432.98,
  'silver_price_per_gram': 76.19,
  'nisab_gold_value': 546803.3,
  'nisab_silver_value': 45333.05,
  'nisab_gold_grams': 85,
  'nisab_silver_grams': 595,
  'source': 'gold-api.com (spot)',
  'fx_source': 'exchangerate-api',
  'is_fallback': false,
  'as_of': '2026-11-27T23:00:34.742+00:00',
  'note': 'Spot prices are indicative.',
};

Map<String, dynamic> pricesUsedJson({String goldSource = 'live'}) => {
  'auto_filled': true,
  'currency': 'EGP',
  'gold_price_per_gram': 6432.98,
  'gold_price_source': goldSource,
  'silver_price_per_gram': 76.19,
  'silver_price_source': 'live',
  'source': 'gold-api.com (spot)',
  'as_of': '2026-11-27T23:00:34.742+00:00',
  'is_fallback': false,
};

/// Trimmed from the real `/api/zakat/nisab?currency=EGP` answer.
Map<String, dynamic> zakatNisabJson({String goldSource = 'live'}) => {
  'currency': 'EGP',
  'gold': {
    'threshold_grams': 85,
    'price_per_gram': 6432.98,
    'monetary_value': 546803.3,
    'note': 'Nisab based on 85 grams of pure gold',
  },
  'silver': {
    'threshold_grams': 595,
    'price_per_gram': 76.19,
    'monetary_value': 45333.05,
    'note': 'Nisab based on 595 grams of pure silver',
  },
  'prices_used': pricesUsedJson(goldSource: goldSource),
  'zakat_rate': '2.5%',
};

/// Trimmed from the real `/api/zakat/calculate` answer.
Map<String, dynamic> zakatCalculationJson() => {
  'zakat_due': 26605.75,
  'zakat_due_formatted': '26605.75',
  'above_nisab': true,
  'nisab_standard': 'silver',
  'nisab_value': 45333.05,
  'nisab_gold_grams': 85,
  'nisab_silver_grams': 595,
  'rate': '2.5%',
  'breakdown': {
    'cash': 1000000,
    'gold_value': 64329.8,
    'silver_value': 0,
    'stocks': 0,
    'business_goods': 0,
    'other_investments': 0,
    'gross_wealth': 1064329.8,
    'liabilities': 100,
    'net_zakatable_wealth': 1064229.8,
  },
  'note': 'Zakat is obligatory on this wealth if held for one full lunar year.',
  'prices_used': pricesUsedJson(),
};

/// The real `/api/zakat/agriculture` answer for 10000, rain.
Map<String, dynamic> zakatAgricultureJson() => {
  'value': 10000,
  'water_source': 'rain',
  'rate': '10%',
  'zakat_due': 1000,
  'note': 'Agricultural Zakat (Ushr) is due at harvest time.',
};

const testInfo = ZakatInfo(
  definition: 'd',
  nisab: NisabGuide(
    goldGrams: 85,
    goldDescription: 'g',
    silverGrams: 595,
    silverDescription: 's',
    note: 'n',
  ),
  rates: ZakatRates(
    general: 'g',
    agricultureRain: 'r',
    agricultureIrrigated: 'i',
  ),
  conditions: ['c'],
  eligibleRecipients: ['e'],
  zakatableAssets: ['z'],
  nonZakatableAssets: ['n'],
  hawl: 'h',
  disclaimer: 'd',
  source: 's',
);

MetalPrices testPrices(String currency) => MetalPrices(
  currency: currency,
  requestedCurrency: currency,
  currencySupported: true,
  goldPricePerGram: 100,
  silverPricePerGram: 1,
  nisabGoldValue: 8500,
  nisabSilverValue: 595,
  nisabGoldGrams: 85,
  nisabSilverGrams: 595,
  source: 'test',
  isFallback: false,
  asOf: null,
  note: '',
);

const testPricesUsed = PricesUsed(
  currency: 'EGP',
  goldPricePerGram: 100,
  silverPricePerGram: 1,
  goldFromUser: false,
  silverFromUser: false,
  source: 'test',
  asOf: null,
  isFallback: false,
);

NisabThresholds testNisab(String currency) => NisabThresholds(
  currency: currency,
  gold: const NisabThreshold(
    thresholdGrams: 85,
    pricePerGram: 100,
    monetaryValue: 8500,
    note: '',
  ),
  silver: const NisabThreshold(
    thresholdGrams: 595,
    pricePerGram: 1,
    monetaryValue: 595,
    note: '',
  ),
  pricesUsed: testPricesUsed,
  zakatRate: '2.5%',
);

const testCalculation = ZakatCalculation(
  zakatDue: 250,
  zakatDueFormatted: '250.00',
  aboveNisab: true,
  nisabStandard: NisabStandard.gold,
  nisabValue: 8500,
  rate: '2.5%',
  breakdown: ZakatBreakdown(
    cash: 10000,
    goldValue: 0,
    silverValue: 0,
    stocks: 0,
    businessGoods: 0,
    otherInvestments: 0,
    grossWealth: 10000,
    liabilities: 0,
    netZakatableWealth: 10000,
  ),
  note: '',
);

const testAgriculture = AgricultureZakat(
  value: 10000,
  waterSource: WaterSource.rain,
  rate: '10%',
  zakatDue: 1000,
  note: '',
);

/// A repo answering from the handlers a test sets, recording each call.
class FakeZakatRepo implements ZakatRepo {
  Future<ApiResult<ZakatInfo>> Function()? onInfo;
  Future<ApiResult<MetalPrices>> Function(String currency)? onPrices;
  Future<ApiResult<NisabThresholds>> Function(String currency)? onNisab;
  Future<ApiResult<ZakatCalculation>> Function(ZakatCalculationInput input)?
  onCalculate;
  Future<ApiResult<AgricultureZakat>> Function(
    double value,
    WaterSource source,
  )?
  onAgriculture;
  Future<ApiResult<String>> Function()? onGetCurrency;
  Future<ApiResult<void>> Function(String code)? onSaveCurrency;

  final List<String> pricesCalls = [];
  final List<String> nisabCalls = [];
  final List<ZakatCalculationInput> calculateCalls = [];
  final List<({double value, WaterSource source})> agricultureCalls = [];
  final List<String> savedCurrencies = [];

  @override
  Future<ApiResult<ZakatInfo>> getInfo() => onInfo!();

  @override
  Future<ApiResult<MetalPrices>> getPrices(String currency) {
    pricesCalls.add(currency);
    return onPrices!(currency);
  }

  @override
  Future<ApiResult<NisabThresholds>> getNisab(
    String currency, {
    double? goldPricePerGram,
    double? silverPricePerGram,
  }) {
    nisabCalls.add(currency);
    return onNisab!(currency);
  }

  @override
  Future<ApiResult<ZakatCalculation>> calculate(ZakatCalculationInput input) {
    calculateCalls.add(input);
    return onCalculate!(input);
  }

  @override
  Future<ApiResult<AgricultureZakat>> calculateAgriculture({
    required double value,
    required WaterSource waterSource,
  }) {
    agricultureCalls.add((value: value, source: waterSource));
    return onAgriculture!(value, waterSource);
  }

  @override
  Future<ApiResult<String>> getPreferredCurrency() =>
      onGetCurrency?.call() ?? Future.value(const ApiResult.success('EGP'));

  @override
  Future<ApiResult<void>> savePreferredCurrency(String code) {
    savedCurrencies.add(code);
    return onSaveCurrency?.call(code) ??
        Future.value(const ApiResult.success(null));
  }
}
