import 'package:mishkat_almasabih/core/networking/ummah_api/json_read.dart';

/// The `data` of `POST /api/zakat/agriculture`.
class AgricultureZakatModel {
  final double value;

  /// `rain` or `irrigation`.
  final String waterSource;
  final String rate;
  final double zakatDue;
  final String note;

  const AgricultureZakatModel({
    required this.value,
    required this.waterSource,
    required this.rate,
    required this.zakatDue,
    required this.note,
  });

  factory AgricultureZakatModel.fromJson(Map<String, dynamic> json) =>
      AgricultureZakatModel(
        value: json.decimal('value'),
        waterSource: json.stringOr('water_source', 'rain'),
        rate: json.string('rate'),
        zakatDue: json.decimal('zakat_due'),
        note: json.stringOr('note'),
      );
}
