import 'package:mishkat_almasabih/core/networking/ummah_api/json_read.dart';

/// `GET /api/qibla`.
class QiblaModel {
  final double qiblaDirection;
  final String compassBearing;
  final double distanceKm;
  final double distanceMiles;
  final double kaabaLatitude;
  final double kaabaLongitude;
  final String note;

  const QiblaModel({
    required this.qiblaDirection,
    required this.compassBearing,
    required this.distanceKm,
    required this.distanceMiles,
    required this.kaabaLatitude,
    required this.kaabaLongitude,
    required this.note,
  });

  factory QiblaModel.fromJson(Map<String, dynamic> json) {
    final kaaba = json.objectOrNull('kaaba_coordinates') ?? const {};
    return QiblaModel(
      qiblaDirection: json.decimal('qibla_direction'),
      compassBearing: json.stringOr('compass_bearing'),
      distanceKm: json.decimal('distance_km'),
      distanceMiles: json.doubleOrNull('distance_miles') ?? 0,
      kaabaLatitude: kaaba.doubleOrNull('latitude') ?? 21.4225,
      kaabaLongitude: kaaba.doubleOrNull('longitude') ?? 39.8262,
      note: json.stringOr('note'),
    );
  }
}
