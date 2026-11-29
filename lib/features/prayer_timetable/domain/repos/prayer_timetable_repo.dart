import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/daily_prayer_times.dart';
import '../entities/monthly_timetable.dart';
import '../entities/prayer_methods_catalogue.dart';
import '../entities/qibla_direction.dart';
import '../entities/ramadan_timetable.dart';
import '../entities/timetable_context.dart';

/// Server timetables (UmmahAPI) for the user's saved prayer location.
abstract class PrayerTimetableRepo {
  /// The saved prayer location, or the app's default when none is saved.
  Future<ApiResult<TimetableLocation>> getLocation();

  Future<ApiResult<TimetableSettings>> getSettings();

  Future<ApiResult<TimetableSettings>> saveSettings(TimetableSettings settings);

  /// The times of [date], a calendar day on the device.
  Future<ApiResult<DailyPrayerTimes>> getDay(
    TimetableContext context,
    DateTime date,
  );

  Future<ApiResult<MonthlyTimetable>> getMonth(
    TimetableContext context, {
    required int year,
    required int month,
  });

  /// The Ramadan beginning in Gregorian [year]; [hijriYear] picks one when
  /// the year holds two, otherwise the first is given.
  Future<ApiResult<RamadanTimetable>> getRamadan(
    TimetableContext context, {
    required int year,
    int? hijriYear,
  });

  Future<ApiResult<QiblaDirection>> getQibla(TimetableLocation location);

  Future<ApiResult<PrayerMethodsCatalogue>> getMethodsCatalogue();
}
