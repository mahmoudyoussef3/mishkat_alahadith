import '../datasources/prayer_timetable_remote_datasource.dart';
import '../models/prayer_query.dart';

/// The names the timetable answers are kept under on the device. Each one
/// changes with every parameter that changes the answer: the location
/// rounded to two decimals, the time zone, the settings and the period.
abstract final class PrayerTimetableCacheKeys {
  static const String _prefix = 'prayer_timetable';

  static const String methods = '$_prefix/methods';
  static const String methodDescriptions = '$_prefix/method_descriptions';

  static String day(PrayerQuery query, DateTime date) =>
      '$_prefix/day/${query.cacheSegment}/'
      '${PrayerTimetableRemoteDataSource.formatDate(date)}';

  static String month(PrayerQuery query, {required int year, required int month}) =>
      '$_prefix/month/${query.cacheSegment}/'
      '$year-${month.toString().padLeft(2, '0')}';

  static String ramadan(PrayerQuery query, {required int year, int? hijriYear}) =>
      '$_prefix/ramadan/${query.cacheSegment}/$year/${hijriYear ?? 'first'}';

  /// The bearing depends on the location alone.
  static String qibla(double latitude, double longitude) =>
      '$_prefix/qibla/${PrayerQuery.coordinatesKey(latitude, longitude)}';
}
