import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/timetable_context.dart';
import '../repos/prayer_timetable_repo.dart';

/// The location and settings the timetables are calculated with. Settings
/// that cannot be read fall back to the defaults rather than block them.
class GetTimetableContextUseCase {
  final PrayerTimetableRepo _repo;

  GetTimetableContextUseCase(this._repo);

  Future<ApiResult<TimetableContext>> call() async {
    final location = await _repo.getLocation();
    final settings = switch (await _repo.getSettings()) {
      ApiSuccess(:final data) => data,
      ApiFailure() => TimetableSettings.defaults,
    };
    return switch (location) {
      ApiSuccess(:final data) => ApiResult.success(
        TimetableContext(location: data, settings: settings),
      ),
      ApiFailure(:final failure) => ApiResult.failure(failure),
    };
  }
}
