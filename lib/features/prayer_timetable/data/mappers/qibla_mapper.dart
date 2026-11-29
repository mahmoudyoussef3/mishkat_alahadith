import '../../domain/entities/qibla_direction.dart';
import '../models/qibla_model.dart';

extension QiblaModelMapper on QiblaModel {
  QiblaDirection toEntity() => QiblaDirection(
    bearing: qiblaDirection,
    compassBearing: compassBearing,
    distanceKm: distanceKm,
    distanceMiles: distanceMiles,
    kaabaLatitude: kaabaLatitude,
    kaabaLongitude: kaabaLongitude,
    note: note,
  );
}
