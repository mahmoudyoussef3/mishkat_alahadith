import 'package:mishkat_almasabih/core/networking/ummah_api/json_read.dart';

/// The `data` of `GET /api/zakat/info`.
class ZakatInfoModel {
  final String definition;
  final double goldGrams;
  final String goldDescription;
  final double silverGrams;
  final String silverDescription;
  final String nisabNote;
  final String rateGeneral;
  final String rateAgricultureRain;
  final String rateAgricultureIrrigated;
  final List<String> conditions;
  final List<String> eligibleRecipients;
  final List<String> zakatableAssets;
  final List<String> nonZakatableAssets;
  final String hawl;
  final String disclaimer;
  final String source;

  const ZakatInfoModel({
    required this.definition,
    required this.goldGrams,
    required this.goldDescription,
    required this.silverGrams,
    required this.silverDescription,
    required this.nisabNote,
    required this.rateGeneral,
    required this.rateAgricultureRain,
    required this.rateAgricultureIrrigated,
    required this.conditions,
    required this.eligibleRecipients,
    required this.zakatableAssets,
    required this.nonZakatableAssets,
    required this.hawl,
    required this.disclaimer,
    required this.source,
  });

  factory ZakatInfoModel.fromJson(Map<String, dynamic> json) {
    final nisab = json.objectOrNull('nisab') ?? const {};
    final gold = nisab.objectOrNull('gold') ?? const {};
    final silver = nisab.objectOrNull('silver') ?? const {};
    final rate = json.objectOrNull('rate') ?? const {};
    return ZakatInfoModel(
      definition: json.string('definition'),
      goldGrams: gold.doubleOrNull('grams') ?? 85,
      goldDescription: gold.stringOr('description'),
      silverGrams: silver.doubleOrNull('grams') ?? 595,
      silverDescription: silver.stringOr('description'),
      nisabNote: nisab.stringOr('note'),
      rateGeneral: rate.stringOr('general'),
      rateAgricultureRain: rate.stringOr('agriculture_rain'),
      rateAgricultureIrrigated: rate.stringOr('agriculture_irrigated'),
      conditions: json.strings('conditions'),
      eligibleRecipients: json.strings('eligible_recipients'),
      zakatableAssets: json.strings('zakatable_assets'),
      nonZakatableAssets: json.strings('non_zakatable_assets'),
      hawl: json.stringOr('hawl'),
      disclaimer: json.stringOr('disclaimer'),
      source: json.stringOr('source'),
    );
  }
}
