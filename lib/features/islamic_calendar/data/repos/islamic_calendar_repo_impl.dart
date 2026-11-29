import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/core/networking/ummah_api/ummah_api_fetcher.dart';

import '../../domain/entities/date_conversion.dart';
import '../../domain/entities/hijri_months.dart';
import '../../domain/entities/islamic_event.dart';
import '../../domain/entities/moon.dart';
import '../../domain/repos/islamic_calendar_repo.dart';
import 'package:mishkat_almasabih/core/networking/ummah_api/device_timezone_datasource.dart';
import '../datasources/islamic_calendar_remote_datasource.dart';
import '../mappers/islamic_calendar_mappers.dart';
import '../models/calendar_date_models.dart';
import '../models/hijri_months_models.dart';
import '../models/islamic_events_model.dart';
import '../models/moon_models.dart';

/// [IslamicCalendarRepo] over UmmahAPI.
///
/// Conversions never change, so they are kept a year; the month tables a
/// month; the new moons a day. What depends on "today" (today's date, the
/// next event, the moon) is always asked first, and kept under the
/// device's day and time zone so an offline answer is never another day's.
class IslamicCalendarRepoImpl implements IslamicCalendarRepo {
  static const String _prefix = 'islamic_calendar';
  static const Duration conversionMaxAge = Duration(days: 365);
  static const Duration monthsMaxAge = Duration(days: 30);
  static const Duration newMoonsMaxAge = Duration(days: 1);

  final IslamicCalendarRemoteDataSource _remote;
  final DeviceTimezoneDataSource _timezone;
  final UmmahApiFetcher _fetcher;
  final DateTime Function() _now;

  IslamicCalendarRepoImpl(
    this._remote,
    this._timezone,
    this._fetcher, {
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  @override
  Future<ApiResult<DateConversion>> getTodayHijri() async {
    final zone = await _timezone.currentTimezone();
    return _fetcher.fetch(
      cacheKey: '$_prefix/today/${_today(zone)}',
      request: () => _remote.todayHijri(timezone: zone),
      parse: (json) => DateConversionModel.fromJson(json).toEntity(),
      policy: UmmahCachePolicy.networkFirst,
    );
  }

  @override
  Future<ApiResult<DateConversion>> hijriFromGregorian(DateTime date) =>
      _fetcher.fetch(
        cacheKey: '$_prefix/hijri-date/${_iso(date)}',
        request: () => _remote.hijriDate(date: date),
        parse: (json) => DateConversionModel.fromJson(json).toEntity(),
        maxAge: conversionMaxAge,
      );

  @override
  Future<ApiResult<DateConversion>> gregorianFromHijri({
    required int year,
    required int month,
    required int day,
  }) => _fetcher.fetch(
    cacheKey: '$_prefix/gregorian-date/$year-$month-$day',
    request: () => _remote.gregorianDate(year: year, month: month, day: day),
    parse: (json) => DateConversionModel.fromJson(json).toEntity(),
    maxAge: conversionMaxAge,
  );

  @override
  Future<ApiResult<List<IslamicMonth>>> getIslamicMonths() => _fetcher.fetch(
    cacheKey: '$_prefix/islamic-months',
    request: _remote.islamicMonths,
    parse: (json) => IslamicMonthsModel.fromJson(json).toEntity(),
    maxAge: monthsMaxAge,
  );

  @override
  Future<ApiResult<IslamicEventsCalendar>> getIslamicEvents() async {
    final zone = await _timezone.currentTimezone();
    // The list never changes but the next event does: asked every time.
    return _fetcher.fetch(
      cacheKey: '$_prefix/events/${_today(zone)}',
      request: () => _remote.islamicEvents(timezone: zone),
      parse: (json) => IslamicEventsModel.fromJson(json).toEntity(),
      policy: UmmahCachePolicy.networkFirst,
    );
  }

  @override
  Future<ApiResult<MoonSnapshot>> getMoon({DateTime? date}) async {
    if (date != null) {
      return _fetcher.fetch(
        cacheKey: '$_prefix/moon/${_iso(date)}',
        request: () => _remote.moon(date: date),
        parse: (json) => MoonSnapshotModel.fromJson(json).toEntity(),
        policy: UmmahCachePolicy.networkFirst,
      );
    }
    final zone = await _timezone.currentTimezone();
    return _fetcher.fetch(
      cacheKey: '$_prefix/moon/now/${_today(zone)}',
      request: () => _remote.moon(timezone: zone),
      parse: (json) => MoonSnapshotModel.fromJson(json).toEntity(),
      policy: UmmahCachePolicy.networkFirst,
    );
  }

  @override
  Future<ApiResult<List<NewMoon>>> getNewMoons({int count = 12}) =>
      _fetcher.fetch(
        cacheKey: '$_prefix/moon-phases/$count',
        request: () => _remote.moonPhases(count: count),
        parse: (json) => NewMoonsModel.fromJson(json).toEntity(),
        maxAge: newMoonsMaxAge,
      );

  @override
  Future<ApiResult<HijriYearCalendar>> getHijriYearCalendar({int? year}) =>
      _fetcher.fetch(
        cacheKey: '$_prefix/moon-months/${year ?? 'current'}',
        request: () => _remote.moonMonths(year: year),
        parse: (json) => HijriYearCalendarModel.fromJson(json).toEntity(),
        // Which year is current changes; a given year's lengths do not.
        policy:
            year == null
                ? UmmahCachePolicy.networkFirst
                : UmmahCachePolicy.cacheFirst,
        maxAge: monthsMaxAge,
      );

  @override
  Future<ApiResult<AstronomicalConversion>> astronomicalHijri(DateTime date) =>
      _fetcher.fetch(
        cacheKey: '$_prefix/moon-hijri/${_iso(date)}',
        request: () => _remote.moonHijri(date),
        parse: (json) => AstronomicalConversionModel.fromJson(json).toEntity(),
        maxAge: conversionMaxAge,
      );

  @override
  Future<ApiResult<AstronomicalConversion>> astronomicalGregorian({
    required int year,
    required int month,
    required int day,
  }) => _fetcher.fetch(
    cacheKey: '$_prefix/moon-gregorian/$year-$month-$day',
    request: () => _remote.moonGregorian(year: year, month: month, day: day),
    parse: (json) => AstronomicalConversionModel.fromJson(json).toEntity(),
    maxAge: conversionMaxAge,
  );

  /// The device's day and zone, naming what "today" meant for an answer.
  String _today(String? zone) => '${_iso(_now())}/${zone ?? 'UTC'}';

  static String _iso(DateTime date) =>
      IslamicCalendarRemoteDataSource.isoDate(date);
}
