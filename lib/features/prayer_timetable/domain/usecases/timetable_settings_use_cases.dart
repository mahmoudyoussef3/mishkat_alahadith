import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/timetable_context.dart';
import '../repos/prayer_timetable_repo.dart';

/// The method, madhab and high-latitude rule the timetables use.
class GetTimetableSettingsUseCase {
  final PrayerTimetableRepo _repo;

  GetTimetableSettingsUseCase(this._repo);

  Future<ApiResult<TimetableSettings>> call() => _repo.getSettings();
}

/// Keeps new timetable settings; the prayer notifications keep theirs.
class SaveTimetableSettingsUseCase {
  final PrayerTimetableRepo _repo;

  SaveTimetableSettingsUseCase(this._repo);

  Future<ApiResult<TimetableSettings>> call(TimetableSettings settings) =>
      _repo.saveSettings(settings);
}
