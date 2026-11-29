import 'package:mishkat_almasabih/core/networking/ummah_api/json_read.dart';

/// `prices_used` of `/api/zakat/nisab` and `/api/zakat/calculate`.
class PricesUsedModel {
  final String currency;
  final double goldPricePerGram;
  final double silverPricePerGram;

  /// `live` or `user`.
  final String goldPriceSource;
  final String silverPriceSource;
  final String source;
  final String? asOf;
  final bool isFallback;

  const PricesUsedModel({
    required this.currency,
    required this.goldPricePerGram,
    required this.silverPricePerGram,
    required this.goldPriceSource,
    required this.silverPriceSource,
    required this.source,
    required this.asOf,
    required this.isFallback,
  });

  factory PricesUsedModel.fromJson(Map<String, dynamic> json) =>
      PricesUsedModel(
        currency: json.stringOr('currency'),
        goldPricePerGram: json.decimal('gold_price_per_gram'),
        silverPricePerGram: json.decimal('silver_price_per_gram'),
        goldPriceSource: json.stringOr('gold_price_source', 'live'),
        silverPriceSource: json.stringOr('silver_price_source', 'live'),
        source: json.stringOr('source'),
        asOf: json.stringOrNull('as_of'),
        isFallback: json.flag('is_fallback'),
      );
}

/// `gold` or `silver` of `/api/zakat/nisab`.
class NisabThresholdModel {
  final double thresholdGrams;
  final double pricePerGram;
  final double monetaryValue;
  final String note;

  const NisabThresholdModel({
    required this.thresholdGrams,
    required this.pricePerGram,
    required this.monetaryValue,
    required this.note,
  });

  factory NisabThresholdModel.fromJson(Map<String, dynamic> json) =>
      NisabThresholdModel(
        thresholdGrams: json.decimal('threshold_grams'),
        pricePerGram: json.decimal('price_per_gram'),
        monetaryValue: json.decimal('monetary_value'),
        note: json.stringOr('note'),
      );
}

/// The `data` of `GET /api/zakat/nisab`.
class NisabModel {
  final String currency;
  final NisabThresholdModel gold;
  final NisabThresholdModel silver;
  final PricesUsedModel pricesUsed;
  final String zakatRate;

  const NisabModel({
    required this.currency,
    required this.gold,
    required this.silver,
    required this.pricesUsed,
    required this.zakatRate,
  });

  factory NisabModel.fromJson(Map<String, dynamic> json) => NisabModel(
    currency: json.string('currency'),
    gold: NisabThresholdModel.fromJson(json.object('gold')),
    silver: NisabThresholdModel.fromJson(json.object('silver')),
    pricesUsed: PricesUsedModel.fromJson(json.object('prices_used')),
    zakatRate: json.stringOr('zakat_rate', '2.5%'),
  );
}
