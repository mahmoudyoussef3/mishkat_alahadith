/// The gold and silver prices a nisab or a calculation was worked out with.
class PricesUsed {
  final String currency;
  final double goldPricePerGram;
  final double silverPricePerGram;

  /// Whether the gold price is the one the user gave, not the live one.
  final bool goldFromUser;
  final bool silverFromUser;
  final String source;
  final DateTime? asOf;
  final bool isFallback;

  const PricesUsed({
    required this.currency,
    required this.goldPricePerGram,
    required this.silverPricePerGram,
    required this.goldFromUser,
    required this.silverFromUser,
    required this.source,
    required this.asOf,
    required this.isFallback,
  });
}
