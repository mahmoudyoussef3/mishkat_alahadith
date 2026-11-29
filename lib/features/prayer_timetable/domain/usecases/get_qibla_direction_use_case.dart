import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/qibla_direction.dart';
import '../entities/timetable_context.dart';
import '../repos/prayer_timetable_repo.dart';

/// The bearing and distance to the Kaaba from a location.
class GetQiblaDirectionUseCase {
  final PrayerTimetableRepo _repo;

  GetQiblaDirectionUseCase(this._repo);

  Future<ApiResult<QiblaDirection>> call(TimetableLocation location) =>
      _repo.getQibla(location);
}
