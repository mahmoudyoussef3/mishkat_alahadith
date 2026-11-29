import 'package:mishkat_almasabih/core/networking/ummah_api/json_read.dart';

import 'nisab_model.dart';

/// `breakdown` of `/api/zakat/calculate`.
class ZakatBreakdownModel {
  final double cash;
  final double goldValue;
  final double silverValue;
  final double stocks;
  final double businessGoods;
  final double otherInvestments;
  final double grossWealth;
  final double liabilities;
  final double netZakatableWealth;

  const ZakatBreakdownModel({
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

  factory ZakatBreakdownModel.fromJson(Map<String, dynamic> json) =>
      ZakatBreakdownModel(
        cash: json.doubleOrNull('cash') ?? 0,
        goldValue: json.doubleOrNull('gold_value') ?? 0,
        silverValue: json.doubleOrNull('silver_value') ?? 0,
        stocks: json.doubleOrNull('stocks') ?? 0,
        businessGoods: json.doubleOrNull('business_goods') ?? 0,
        otherInvestments: json.doubleOrNull('other_investments') ?? 0,
        grossWealth: json.decimal('gross_wealth'),
        liabilities: json.doubleOrNull('liabilities') ?? 0,
        netZakatableWealth: json.decimal('net_zakatable_wealth'),
      );
}

/// The `data` of `POST /api/zakat/calculate`.
class ZakatCalculationModel {
  final double zakatDue;
  final String zakatDueFormatted;
  final bool aboveNisab;

  /// `gold` or `silver`.
  final String nisabStandard;
  final double nisabValue;
  final String rate;
  final ZakatBreakdownModel breakdown;
  final String note;
  final PricesUsedModel? pricesUsed;
  final List<String> warnings;

  const ZakatCalculationModel({
    required this.zakatDue,
    required this.zakatDueFormatted,
    required this.aboveNisab,
    required this.nisabStandard,
    required this.nisabValue,
    required this.rate,
    required this.breakdown,
    required this.note,
    required this.pricesUsed,
    required this.warnings,
  });

  factory ZakatCalculationModel.fromJson(Map<String, dynamic> json) {
    final zakatDue = json.decimal('zakat_due');
    final pricesUsed = json.objectOrNull('prices_used');
    return ZakatCalculationModel(
      zakatDue: zakatDue,
      zakatDueFormatted: json.stringOr(
        'zakat_due_formatted',
        zakatDue.toStringAsFixed(2),
      ),
      aboveNisab: json.flag('above_nisab'),
      nisabStandard: json.stringOr('nisab_standard', 'gold'),
      nisabValue: json.decimal('nisab_value'),
      rate: json.stringOr('rate', '2.5%'),
      breakdown: ZakatBreakdownModel.fromJson(json.object('breakdown')),
      note: json.stringOr('note'),
      pricesUsed:
          pricesUsed == null ? null : PricesUsedModel.fromJson(pricesUsed),
      warnings: json.strings('warnings'),
    );
  }
}
