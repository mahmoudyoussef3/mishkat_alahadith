import 'package:mishkat_almasabih/core/networking/ummah_api/ummah_api_client.dart';
import 'package:mishkat_almasabih/core/networking/ummah_api/ummah_api_endpoints.dart';

import '../../domain/entities/calendar_range.dart';
import 'package:mishkat_almasabih/core/networking/ummah_api/device_timezone_datasource.dart';

/// UmmahAPI's Islamic calendar and moon sighting endpoints, one method
/// each, answering the envelope's raw `data`.
///
/// Inputs are checked against the documented ranges before anything is
/// sent; a value out of range throws an [ArgumentError].
class IslamicCalendarRemoteDataSource {
  final UmmahApiClient _client;

  IslamicCalendarRemoteDataSource(this._client);

  /// `GET /api/hijri-date`: [date] in the Hijri calendar, or today in
  /// [timezone] when [date] is null.
  Future<Map<String, dynamic>> hijriDate({
    DateTime? date,
    String? timezone,
  }) async => _client.getData(
    UmmahApiEndpoints.hijriDate,
    query: {'date': _gregorian(date), 'timezone': _zone(timezone)},
  );

  /// `GET /api/gregorian-date`: a Hijri day in the Gregorian calendar.
  Future<Map<String, dynamic>> gregorianDate({
    required int year,
    required int month,
    required int day,
  }) async => _client.getData(
    UmmahApiEndpoints.gregorianDate,
    query: _hijriDay(year, month, day),
  );

  /// `GET /api/today-hijri`.
  Future<Map<String, dynamic>> todayHijri({String? timezone}) async =>
      _client.getData(
        UmmahApiEndpoints.todayHijri,
        query: {'timezone': _zone(timezone)},
      );

  /// `GET /api/islamic-months`.
  Future<Map<String, dynamic>> islamicMonths() async =>
      _client.getData(UmmahApiEndpoints.islamicMonths);

  /// `GET /api/islamic-events`.
  Future<Map<String, dynamic>> islamicEvents({String? timezone}) async =>
      _client.getData(
        UmmahApiEndpoints.islamicEvents,
        query: {'timezone': _zone(timezone)},
      );

  /// `GET /api/moon`: the moon at 12:00 UTC on [date], or right now (today
  /// decided in [timezone]) when [date] is null.
  Future<Map<String, dynamic>> moon({DateTime? date, String? timezone}) async =>
      _client.getData(
        UmmahApiEndpoints.moon,
        query: {'date': _gregorian(date), 'timezone': _zone(timezone)},
      );

  /// `GET /api/moon/phases`: the next [count] (1–24) new moons.
  Future<Map<String, dynamic>> moonPhases({required int count}) async {
    if (count < 1 || count > IslamicCalendarRange.maxNewMoons) {
      throw ArgumentError.value(count, 'count', 'Must be 1 to 24');
    }
    return _client.getData(
      UmmahApiEndpoints.moonPhases,
      query: {'count': count},
    );
  }

  /// `GET /api/moon/months`: the month lengths of Hijri [year], or of the
  /// current one when null.
  Future<Map<String, dynamic>> moonMonths({int? year}) async {
    if (year != null) _checkHijriYear(year);
    return _client.getData(UmmahApiEndpoints.moonMonths, query: {'year': year});
  }

  /// `GET /api/moon/hijri`: the Gregorian [date] in the Hijri calendar.
  Future<Map<String, dynamic>> moonHijri(DateTime date) async {
    _checkGregorian(date);
    return _client.getData(
      UmmahApiEndpoints.moonHijri,
      query: {'year': date.year, 'month': date.month, 'day': date.day},
    );
  }

  /// `GET /api/moon/gregorian`: a Hijri day in the Gregorian calendar.
  Future<Map<String, dynamic>> moonGregorian({
    required int year,
    required int month,
    required int day,
  }) async => _client.getData(
    UmmahApiEndpoints.moonGregorian,
    query: _hijriDay(year, month, day),
  );

  /// [date] as `YYYY-MM-DD`.
  static String isoDate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  static String? _gregorian(DateTime? date) {
    if (date == null) return null;
    _checkGregorian(date);
    return isoDate(date);
  }

  static void _checkGregorian(DateTime date) {
    if (!IslamicCalendarRange.coversGregorian(date)) {
      throw ArgumentError.value(
        isoDate(date),
        'date',
        'Outside 1937-03-14 to 2077-11-16',
      );
    }
  }

  static void _checkHijriYear(int year) {
    if (!IslamicCalendarRange.coversHijriYear(year)) {
      throw ArgumentError.value(
        year,
        'year',
        'Hijri year must be 1356 to 1500',
      );
    }
  }

  static Map<String, Object?> _hijriDay(int year, int month, int day) {
    _checkHijriYear(year);
    if (!IslamicCalendarRange.isHijriMonthDay(month, day)) {
      throw ArgumentError('Not a Hijri day: $month/$day');
    }
    return {'year': year, 'month': month, 'day': day};
  }

  static String? _zone(String? timezone) {
    if (timezone == null) return null;
    if (!DeviceTimezoneDataSource.isIanaZone(timezone)) {
      throw ArgumentError('Not an IANA time zone');
    }
    return timezone;
  }
}
