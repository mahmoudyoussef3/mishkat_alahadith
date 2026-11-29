/// The eight points of the compass.
enum CompassPoint {
  north,
  northEast,
  east,
  southEast,
  south,
  southWest,
  west,
  northWest;

  /// The point nearest [degrees] clockwise from true north; any angle is
  /// taken modulo a full turn.
  static CompassPoint fromBearing(double degrees) {
    final normalized = degrees % 360;
    final index = ((normalized + 22.5) ~/ 45) % 8;
    return values[index];
  }
}

/// The way to the Kaaba from a location.
class QiblaDirection {
  /// Degrees clockwise from true (geographic) north.
  final double bearing;

  /// The server's 16-point label, such as "SE" or "WNW".
  final String compassBearing;
  final double distanceKm;
  final double distanceMiles;
  final double kaabaLatitude;
  final double kaabaLongitude;

  /// That the bearing is from true north, not magnetic north.
  final String note;

  const QiblaDirection({
    required this.bearing,
    required this.compassBearing,
    required this.distanceKm,
    required this.distanceMiles,
    required this.kaabaLatitude,
    required this.kaabaLongitude,
    required this.note,
  });

  CompassPoint get point => CompassPoint.fromBearing(bearing);
}
