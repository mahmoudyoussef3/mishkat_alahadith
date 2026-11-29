import 'package:mishkat_almasabih/core/networking/ummah_api/ummah_api_client.dart';
import 'package:mishkat_almasabih/core/networking/ummah_api/ummah_api_endpoints.dart';

import '../models/prayer_query.dart';

/// The six UmmahAPI prayer endpoints. Each returns the answer's `data`;
/// inputs out of the documented ranges throw [ArgumentError] before
/// anything is sent.
class PrayerTimetableRemoteDataSource {
  /// The Gregorian years `/api/ramadan/{year}` covers (Umm al-Qura).
  static const int firstRamadanYear = 1938;
  static const int lastRamadanYear = 2077;

  final UmmahApiClient _client;

  PrayerTimetableRemoteDataSource(this._client);

  /// `GET /api/prayer-times` for [date], with the nearest town.
  Future<Map<String, dynamic>> getPrayerTimes(
    PrayerQuery query, {
    required DateTime date,
  }) async => _client.getData(
    UmmahApiEndpoints.prayerTimes,
    query: {
      ...query.toQuery(),
      'date': formatDate(date),
      'nearest_city': 'true',
    },
  );

  /// `GET /api/prayer-methods`.
  Future<Map<String, dynamic>> getPrayerMethods() =>
      _client.getData(UmmahApiEndpoints.prayerMethods);

  /// `GET /api/prayer-times/methods`.
  Future<Map<String, dynamic>> getPrayerTimesMethods() =>
      _client.getData(UmmahApiEndpoints.prayerTimesMethods);

  /// `GET /api/prayer-times/month`.
  Future<Map<String, dynamic>> getMonth(
    PrayerQuery query, {
    required int year,
    required int month,
  }) async {
    if (month < 1 || month > 12) {
      throw ArgumentError.value(month, 'month', 'Out of 1..12');
    }
    if (year < 1 || year > 9999) {
      throw ArgumentError.value(year, 'year', 'Out of 1..9999');
    }
    return _client.getData(
      UmmahApiEndpoints.prayerTimesMonth,
      query: {...query.toQuery(), 'month': month, 'year': year},
    );
  }

  /// `GET /api/ramadan/{year}`; [hijriYear] picks one of two Ramadans.
  Future<Map<String, dynamic>> getRamadan(
    PrayerQuery query, {
    required int year,
    int? hijriYear,
  }) async {
    if (year < firstRamadanYear || year > lastRamadanYear) {
      throw ArgumentError.value(
        year,
        'year',
        'Out of $firstRamadanYear..$lastRamadanYear',
      );
    }
    if (hijriYear != null && (hijriYear < 1300 || hijriYear > 1600)) {
      throw ArgumentError.value(hijriYear, 'hijriYear', 'Out of 1300..1600');
    }
    return _client.getData(
      UmmahApiEndpoints.ramadan(year),
      query: {...query.toQuery(), 'hijri_year': hijriYear},
    );
  }

  /// `GET /api/qibla`.
  Future<Map<String, dynamic>> getQibla({
    required double latitude,
    required double longitude,
  }) async {
    PrayerQuery.checkCoordinates(latitude, longitude);
    return _client.getData(
      UmmahApiEndpoints.qibla,
      query: {'lat': latitude, 'lng': longitude},
    );
  }

  /// "2026-11-28".
  static String formatDate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}
