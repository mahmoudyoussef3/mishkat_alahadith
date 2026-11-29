/// How crops were watered: by rain, rivers and springs (10%), or by
/// irrigation that cost the farmer (5%).
enum WaterSource { rain, irrigation }

/// The zakat (Ushr) due on a harvest.
class AgricultureZakat {
  final double value;
  final WaterSource waterSource;

  /// As the API words it, e.g. «10%».
  final String rate;
  final double zakatDue;

  /// In English.
  final String note;

  const AgricultureZakat({
    required this.value,
    required this.waterSource,
    required this.rate,
    required this.zakatDue,
    required this.note,
  });
}
