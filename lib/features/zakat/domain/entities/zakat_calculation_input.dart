import 'zakat_calculation.dart';
import 'zakat_currencies.dart';

/// What the zakat on wealth is calculated from, in [currency]. Amounts are
/// non-negative; a null price is filled in live.
class ZakatCalculationInput {
  final String currency;
  final NisabStandard nisabStandard;
  final double cash;
  final double goldGrams;
  final double silverGrams;
  final double stocks;
  final double businessGoods;
  final double otherInvestments;
  final double liabilities;
  final double? goldPricePerGram;
  final double? silverPricePerGram;

  const ZakatCalculationInput({
    required this.currency,
    this.nisabStandard = NisabStandard.gold,
    this.cash = 0,
    this.goldGrams = 0,
    this.silverGrams = 0,
    this.stocks = 0,
    this.businessGoods = 0,
    this.otherInvestments = 0,
    this.liabilities = 0,
    this.goldPricePerGram,
    this.silverPricePerGram,
  });

  /// Whether every amount is a finite non-negative number, every given
  /// price positive, and [currency] a currency code.
  bool get isValid =>
      ZakatCurrencies.isValidCode(currency) &&
      [
        cash,
        goldGrams,
        silverGrams,
        stocks,
        businessGoods,
        otherInvestments,
        liabilities,
      ].every(_isAmount) &&
      [
        goldPricePerGram,
        silverPricePerGram,
      ].every((price) => price == null || (_isAmount(price) && price > 0));

  static bool _isAmount(double value) => value.isFinite && value >= 0;
}
