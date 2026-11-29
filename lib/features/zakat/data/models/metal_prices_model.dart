import 'package:mishkat_almasabih/core/networking/ummah_api/json_read.dart';

/// The `data` of `GET /api/zakat/prices`.
class MetalPricesModel {
  final String currency;
  final String requestedCurrency;
  final bool currencySupported;
  final double goldPricePerGram;
  final double silverPricePerGram;
  final double nisabGoldValue;
  final double nisabSilverValue;
  final double nisabGoldGrams;
  final double nisabSilverGrams;
  final String source;
  final bool isFallback;
  final String? asOf;
  final String note;

  const MetalPricesModel({
    required this.currency,
    required this.requestedCurrency,
    required this.currencySupported,
    required this.goldPricePerGram,
    required this.silverPricePerGram,
    required this.nisabGoldValue,
    required this.nisabSilverValue,
    required this.nisabGoldGrams,
    required this.nisabSilverGrams,
    required this.source,
    required this.isFallback,
    required this.asOf,
    required this.note,
  });

  factory MetalPricesModel.fromJson(Map<String, dynamic> json) {
    final currency = json.string('currency');
    return MetalPricesModel(
      currency: currency,
      requestedCurrency: json.stringOr('requested_currency', currency),
      currencySupported: json.flag('currency_supported', fallback: true),
      goldPricePerGram: json.decimal('gold_price_per_gram'),
      silverPricePerGram: json.decimal('silver_price_per_gram'),
      nisabGoldValue: json.decimal('nisab_gold_value'),
      nisabSilverValue: json.decimal('nisab_silver_value'),
      nisabGoldGrams: json.doubleOrNull('nisab_gold_grams') ?? 85,
      nisabSilverGrams: json.doubleOrNull('nisab_silver_grams') ?? 595,
      source: json.stringOr('source'),
      isFallback: json.flag('is_fallback'),
      asOf: json.stringOrNull('as_of'),
      note: json.stringOr('note'),
    );
  }
}
