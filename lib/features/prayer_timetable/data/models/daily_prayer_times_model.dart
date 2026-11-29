import 'package:mishkat_almasabih/core/networking/ummah_api/json_read.dart';

/// `GET /api/prayer-times` with `nearest_city=true`.
class DailyPrayerTimesModel {
  final String date;
  final String timezone;
  final NearestCityModel? city;
  final String calculationMethod;
  final String madhab;
  final String highLatitudeRule;

  /// "HH:MM" by key (`imsak`, `fajr` … `isha`).
  final Map<String, String> prayerTimes;

  /// ISO 8601 with offset by key.
  final Map<String, String> prayerDatetimes;

  const DailyPrayerTimesModel({
    required this.date,
    required this.timezone,
    required this.calculationMethod,
    required this.madhab,
    required this.highLatitudeRule,
    required this.prayerTimes,
    required this.prayerDatetimes,
    this.city,
  });

  factory DailyPrayerTimesModel.fromJson(Map<String, dynamic> json) =>
      DailyPrayerTimesModel(
        date: json.string('date'),
        timezone: json.stringOr('timezone'),
        city: switch (json.objectOrNull('location')?.objectOrNull('city')) {
          final Map<String, dynamic> city => NearestCityModel.tryFromJson(city),
          null => null,
        },
        calculationMethod: json.stringOr('calculation_method'),
        madhab: json.stringOr('madhab'),
        highLatitudeRule: json.stringOr('high_latitude_rule'),
        prayerTimes: json.stringMap('prayer_times'),
        prayerDatetimes: json.stringMap('prayer_datetimes'),
      );
}

/// `location.city`: the town the coordinates are in.
class NearestCityModel {
  final String name;
  final String? countryCode;
  final double? distanceKm;

  const NearestCityModel({
    required this.name,
    this.countryCode,
    this.distanceKm,
  });

  /// Null when the town has no name.
  static NearestCityModel? tryFromJson(Map<String, dynamic> json) {
    final name = json.stringOrNull('name')?.trim();
    if (name == null || name.isEmpty) return null;
    return NearestCityModel(
      name: name,
      countryCode: json.stringOrNull('country_code'),
      distanceKm: json.doubleOrNull('distance_km'),
    );
  }
}
