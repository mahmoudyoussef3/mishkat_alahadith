/// The body of `POST /api/zakat/calculate`.
class ZakatCalculationRequestModel {
  final String currency;

  /// `gold` or `silver`.
  final String nisabStandard;
  final double cash;
  final double goldGrams;
  final double silverGrams;
  final double stocks;
  final double businessGoods;
  final double otherInvestments;
  final double liabilities;
  final double? goldPricePerGram;
  final double? silverPricePerGram;

  const ZakatCalculationRequestModel({
    required this.currency,
    required this.nisabStandard,
    required this.cash,
    required this.goldGrams,
    required this.silverGrams,
    required this.stocks,
    required this.businessGoods,
    required this.otherInvestments,
    required this.liabilities,
    this.goldPricePerGram,
    this.silverPricePerGram,
  });

  /// Plain non-negative numbers, as the API requires; a price left out is
  /// filled in live in [currency].
  Map<String, Object?> toJson() => {
    'cash': plainNumber(cash),
    'currency': currency,
    'gold_grams': plainNumber(goldGrams),
    'silver_grams': plainNumber(silverGrams),
    if (goldPricePerGram case final price?)
      'gold_price_per_gram': plainNumber(price),
    if (silverPricePerGram case final price?)
      'silver_price_per_gram': plainNumber(price),
    'nisab_standard': nisabStandard,
    'stocks': plainNumber(stocks),
    'business_goods': plainNumber(businessGoods),
    'other_investments': plainNumber(otherInvestments),
    'liabilities': plainNumber(liabilities),
  };
}

/// The body of `POST /api/zakat/agriculture`.
class AgricultureZakatRequestModel {
  final double value;

  /// `rain` or `irrigation`.
  final String waterSource;

  const AgricultureZakatRequestModel({
    required this.value,
    required this.waterSource,
  });

  Map<String, Object?> toJson() => {
    'value': plainNumber(value),
    'water_source': waterSource,
  };
}

/// A whole amount as an integer (`1000`, not `1000.0`), any other as is.
num plainNumber(double value) =>
    value == value.truncateToDouble() && value.abs() < 1e15
        ? value.toInt()
        : value;
