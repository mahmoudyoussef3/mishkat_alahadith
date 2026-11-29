import 'prices_used.dart';

/// Which metal's nisab wealth is measured against.
enum NisabStandard { gold, silver }

/// The wealth a calculation added up, in the user's currency.
class ZakatBreakdown {
  final double cash;
  final double goldValue;
  final double silverValue;
  final double stocks;
  final double businessGoods;
  final double otherInvestments;
  final double grossWealth;
  final double liabilities;
  final double netZakatableWealth;

  const ZakatBreakdown({
    required this.cash,
    required this.goldValue,
    required this.silverValue,
    required this.stocks,
    required this.businessGoods,
    required this.otherInvestments,
    required this.grossWealth,
    required this.liabilities,
    required this.netZakatableWealth,
  });
}

/// The zakat due on a person's wealth.
class ZakatCalculation {
  final double zakatDue;

  /// As the API formats it, e.g. «26605.75».
  final String zakatDueFormatted;
  final bool aboveNisab;
  final NisabStandard nisabStandard;
  final double nisabValue;

  /// As the API words it, e.g. «2.5%».
  final String rate;
  final ZakatBreakdown breakdown;

  /// In English.
  final String note;
  final PricesUsed? pricesUsed;

  /// In English; empty unless the API warns, e.g. of prices in another
  /// currency.
  final List<String> warnings;

  const ZakatCalculation({
    required this.zakatDue,
    required this.zakatDueFormatted,
    required this.aboveNisab,
    required this.nisabStandard,
    required this.nisabValue,
    required this.rate,
    required this.breakdown,
    required this.note,
    this.pricesUsed,
    this.warnings = const [],
  });
}
