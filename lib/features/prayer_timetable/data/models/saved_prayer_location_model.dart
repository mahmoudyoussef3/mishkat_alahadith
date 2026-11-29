import 'package:mishkat_almasabih/core/networking/ummah_api/json_read.dart';

import 'prayer_query.dart';

/// The prayer location the app saved (`PrayerLocationStore`): JSON with
/// `latitude`, `longitude` and `cityName`.
class SavedPrayerLocationModel {
  final double latitude;
  final double longitude;
  final String? cityName;

  const SavedPrayerLocationModel({
    required this.latitude,
    required this.longitude,
    this.cityName,
  });

  /// Null when the coordinates are missing or out of range.
  static SavedPrayerLocationModel? tryFromJson(Map<String, dynamic> json) {
    final latitude = json.doubleOrNull('latitude');
    final longitude = json.doubleOrNull('longitude');
    if (latitude == null ||
        longitude == null ||
        !PrayerQuery.isValidLatitude(latitude) ||
        !PrayerQuery.isValidLongitude(longitude)) {
      return null;
    }
    return SavedPrayerLocationModel(
      latitude: latitude,
      longitude: longitude,
      cityName: json.stringOrNull('cityName'),
    );
  }
}
