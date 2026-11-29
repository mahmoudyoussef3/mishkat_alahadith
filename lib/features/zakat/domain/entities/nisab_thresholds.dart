import 'prices_used.dart';

/// One nisab standard: its weight, the price of a gram, and their value.
class NisabThreshold {
  final double thresholdGrams;
  final double pricePerGram;
  final double monetaryValue;

  /// In English.
  final String note;

  const NisabThreshold({
    required this.thresholdGrams,
    required this.pricePerGram,
    required this.monetaryValue,
    required this.note,
  });
}

/// The gold and silver nisab in a currency.
class NisabThresholds {
  final String currency;
  final NisabThreshold gold;
  final NisabThreshold silver;
  final PricesUsed pricesUsed;

  /// As the API words it, e.g. «2.5%».
  final String zakatRate;

  const NisabThresholds({
    required this.currency,
    required this.gold,
    required this.silver,
    required this.pricesUsed,
    required this.zakatRate,
  });
}
