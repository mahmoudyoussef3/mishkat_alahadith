import '../../domain/entities/timetable_context.dart';

/// The parameters every timetable request shares, checked before they are
/// sent and named for the device cache.
///
/// Coordinates are rounded to two decimals (about a kilometre), which
/// changes the times by seconds at most: the cached answers are shared
/// across a neighbourhood, and the third-party service is never told more
/// precisely where the user is.
class PrayerQuery {
  final double latitude;
  final double longitude;
  final String method;
  final String madhab;
  final String? highLatitudeRule;

  /// The device's IANA zone; null lets the server infer it.
  final String? timezone;

  const PrayerQuery({
    required this.latitude,
    required this.longitude,
    required this.method,
    required this.madhab,
    this.highLatitudeRule,
    this.timezone,
  });

  factory PrayerQuery.of(TimetableContext context, {String? timezone}) =>
      PrayerQuery(
        latitude: roundCoordinate(context.location.latitude),
        longitude: roundCoordinate(context.location.longitude),
        method: context.settings.method,
        madhab: context.settings.madhab,
        highLatitudeRule: context.settings.highLatitudeRule,
        timezone: timezone,
      );

  /// [value] to two decimals; never "-0.00".
  static double roundCoordinate(double value) {
    final rounded = (value * 100).roundToDouble() / 100;
    return rounded == 0 ? 0 : rounded;
  }

  /// "30.04,31.24": a location as the cache keys name it.
  static String coordinatesKey(double latitude, double longitude) =>
      '${roundCoordinate(latitude).toStringAsFixed(2)},'
      '${roundCoordinate(longitude).toStringAsFixed(2)}';

  /// Letters, digits, `_` and `-`: method keys and their aliases
  /// (`umm-al-qura`), madhabs and rules.
  static bool isSafeToken(String? value) =>
      value != null && _token.hasMatch(value);

  /// An IANA zone such as `Africa/Cairo` or `Etc/GMT+3`.
  static bool isSafeTimezone(String? value) =>
      value != null && _timezone.hasMatch(value);

  static bool isValidLatitude(double value) =>
      value.isFinite && value >= -90 && value <= 90;

  static bool isValidLongitude(double value) =>
      value.isFinite && value >= -180 && value <= 180;

  static final RegExp _token = RegExp(r'^[A-Za-z0-9_-]{1,40}$');
  static final RegExp _timezone = RegExp(r'^[A-Za-z0-9_+\-/]{1,64}$');

  /// The part of a cache key every timetable shares: location, zone and
  /// settings.
  String get cacheSegment =>
      '${coordinatesKey(latitude, longitude)}/${timezone ?? 'auto'}/'
      '$method/$madhab/${highLatitudeRule ?? 'default'}';

  /// The query parameters; throws [ArgumentError] for a value the API would
  /// refuse or that could reshape the request.
  Map<String, Object?> toQuery() {
    checkCoordinates(latitude, longitude);
    if (!isSafeToken(method)) {
      throw ArgumentError.value(method, 'method', 'Not a method key');
    }
    if (!isSafeToken(madhab)) {
      throw ArgumentError.value(madhab, 'madhab', 'Not a madhab');
    }
    final rule = highLatitudeRule;
    if (rule != null && !isSafeToken(rule)) {
      throw ArgumentError.value(rule, 'highLatitudeRule', 'Not a rule');
    }
    final zone = timezone;
    if (zone != null && !isSafeTimezone(zone)) {
      throw ArgumentError.value(zone, 'timezone', 'Not an IANA zone');
    }
    return {
      'lat': latitude,
      'lng': longitude,
      'method': method,
      'madhab': madhab,
      'timezone': zone,
      'highLatitudeRule': rule,
    };
  }

  static void checkCoordinates(double latitude, double longitude) {
    if (!isValidLatitude(latitude)) {
      throw ArgumentError.value(latitude, 'latitude', 'Out of -90..90');
    }
    if (!isValidLongitude(longitude)) {
      throw ArgumentError.value(longitude, 'longitude', 'Out of -180..180');
    }
  }
}
