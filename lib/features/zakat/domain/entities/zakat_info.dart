/// The educational guide of `/api/zakat/info`. Its texts are in English.
class ZakatInfo {
  final String definition;
  final NisabGuide nisab;
  final ZakatRates rates;
  final List<String> conditions;
  final List<String> eligibleRecipients;
  final List<String> zakatableAssets;
  final List<String> nonZakatableAssets;

  /// What the lunar year of holding is.
  final String hawl;
  final String disclaimer;
  final String source;

  const ZakatInfo({
    required this.definition,
    required this.nisab,
    required this.rates,
    required this.conditions,
    required this.eligibleRecipients,
    required this.zakatableAssets,
    required this.nonZakatableAssets,
    required this.hawl,
    required this.disclaimer,
    required this.source,
  });
}

/// The two nisab standards as the guide explains them.
class NisabGuide {
  final double goldGrams;
  final String goldDescription;
  final double silverGrams;
  final String silverDescription;
  final String note;

  const NisabGuide({
    required this.goldGrams,
    required this.goldDescription,
    required this.silverGrams,
    required this.silverDescription,
    required this.note,
  });
}

/// The rates as the guide words them, e.g. «2.5% (1/40) on cash…».
class ZakatRates {
  final String general;
  final String agricultureRain;
  final String agricultureIrrigated;

  const ZakatRates({
    required this.general,
    required this.agricultureRain,
    required this.agricultureIrrigated,
  });
}
