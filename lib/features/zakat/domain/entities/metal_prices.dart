/// Today's gold and silver prices, and the nisab values they make.
class MetalPrices {
  /// The currency the prices are in. Differs from [requestedCurrency] when
  /// that one is not supported; the prices are then in USD.
  final String currency;
  final String requestedCurrency;
  final bool currencySupported;
  final double goldPricePerGram;
  final double silverPricePerGram;
  final double nisabGoldValue;
  final double nisabSilverValue;
  final double nisabGoldGrams;
  final double nisabSilverGrams;

  /// Where the prices come from, e.g. «gold-api.com (spot)».
  final String source;

  /// Whether stand-in prices are served because live ones were unavailable.
  final bool isFallback;

  /// When the prices were taken; null when the API gives no time.
  final DateTime? asOf;

  /// In English.
  final String note;

  const MetalPrices({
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
}
