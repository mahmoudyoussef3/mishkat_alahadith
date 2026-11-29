/// Where the timetables are calculated for.
class TimetableLocation {
  final double latitude;
  final double longitude;

  /// As saved with the location; null when it was saved without one.
  final String? cityName;

  /// False when the user never saved a location and the app's default
  /// (Cairo) stands in.
  final bool isSaved;

  const TimetableLocation({
    required this.latitude,
    required this.longitude,
    required this.isSaved,
    this.cityName,
  });

  @override
  bool operator ==(Object other) =>
      other is TimetableLocation &&
      other.latitude == latitude &&
      other.longitude == longitude &&
      other.cityName == cityName &&
      other.isSaved == isSaved;

  @override
  int get hashCode => Object.hash(latitude, longitude, cityName, isSaved);
}

/// How the timetables here are calculated. They are separate from the
/// settings of the app's prayer notifications.
class TimetableSettings {
  static const String defaultMethod = 'Egyptian';
  static const String defaultMadhab = 'Shafi';

  static const TimetableSettings defaults = TimetableSettings(
    method: defaultMethod,
    madhab: defaultMadhab,
  );

  /// An UmmahAPI method key, such as `Egyptian` or `UmmAlQura`.
  final String method;

  /// `Shafi`, `Hanafi`, `Maliki` or `Hanbali`.
  final String madhab;

  /// One of the API's options (`recommended`, `MiddleOfNight`…); null
  /// leaves the server's default.
  final String? highLatitudeRule;

  const TimetableSettings({
    required this.method,
    required this.madhab,
    this.highLatitudeRule,
  });

  TimetableSettings withMethod(String method) => TimetableSettings(
    method: method,
    madhab: madhab,
    highLatitudeRule: highLatitudeRule,
  );

  TimetableSettings withMadhab(String madhab) => TimetableSettings(
    method: method,
    madhab: madhab,
    highLatitudeRule: highLatitudeRule,
  );

  TimetableSettings withHighLatitudeRule(String? rule) =>
      TimetableSettings(method: method, madhab: madhab, highLatitudeRule: rule);

  @override
  bool operator ==(Object other) =>
      other is TimetableSettings &&
      other.method == method &&
      other.madhab == madhab &&
      other.highLatitudeRule == highLatitudeRule;

  @override
  int get hashCode => Object.hash(method, madhab, highLatitudeRule);

  @override
  String toString() => 'TimetableSettings($method, $madhab, $highLatitudeRule)';
}

/// The location and settings every timetable request is made with.
class TimetableContext {
  final TimetableLocation location;
  final TimetableSettings settings;

  const TimetableContext({required this.location, required this.settings});

  @override
  bool operator ==(Object other) =>
      other is TimetableContext &&
      other.location == location &&
      other.settings == settings;

  @override
  int get hashCode => Object.hash(location, settings);
}
