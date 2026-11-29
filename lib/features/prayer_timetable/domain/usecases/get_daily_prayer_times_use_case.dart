import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/daily_prayer_times.dart';
import '../entities/timetable_context.dart';
import '../repos/prayer_timetable_repo.dart';

/// The server's prayer times for one calendar day.
class GetDailyPrayerTimesUseCase {
  final PrayerTimetableRepo _repo;

  GetDailyPrayerTimesUseCase(this._repo);

  /// Only [date]'s year, month and day count.
  Future<ApiResult<DailyPrayerTimes>> call(
    TimetableContext context,
    DateTime date,
  ) => _repo.getDay(context, DateTime(date.year, date.month, date.day));
}
