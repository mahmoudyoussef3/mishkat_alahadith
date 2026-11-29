import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/date_conversion.dart';
import '../entities/hijri_months.dart';
import '../entities/islamic_event.dart';
import '../entities/moon.dart';

/// The Hijri calendar, its events and the moon, from UmmahAPI.
///
/// "Today" is the device's day in its own time zone. A Hijri day that does
/// not exist (the 30th of a 29-day month) fails with a
/// `ServerFailure(statusCode: 400)`.
abstract class IslamicCalendarRepo {
  /// Today in both calendars.
  Future<ApiResult<DateConversion>> getTodayHijri();

  /// The Hijri day of the Gregorian [date].
  Future<ApiResult<DateConversion>> hijriFromGregorian(DateTime date);

  /// The Gregorian day of a Hijri day.
  Future<ApiResult<DateConversion>> gregorianFromHijri({
    required int year,
    required int month,
    required int day,
  });

  /// The twelve months and what each is known for.
  Future<ApiResult<List<IslamicMonth>>> getIslamicMonths();

  /// Today, the next event and every yearly event.
  Future<ApiResult<IslamicEventsCalendar>> getIslamicEvents();

  /// The moon on [date], or right now when null.
  Future<ApiResult<MoonSnapshot>> getMoon({DateTime? date});

  /// The next [count] new moons (1–24).
  Future<ApiResult<List<NewMoon>>> getNewMoons({int count = 12});

  /// The real month lengths of Hijri [year], or of the current one.
  Future<ApiResult<HijriYearCalendar>> getHijriYearCalendar({int? year});

  /// The moon service's Hijri day of the Gregorian [date].
  Future<ApiResult<AstronomicalConversion>> astronomicalHijri(DateTime date);

  /// The moon service's Gregorian day of a Hijri day.
  Future<ApiResult<AstronomicalConversion>> astronomicalGregorian({
    required int year,
    required int month,
    required int day,
  });
}
