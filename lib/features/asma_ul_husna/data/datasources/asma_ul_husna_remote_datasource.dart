import 'package:mishkat_almasabih/core/networking/ummah_api/ummah_api_client.dart';
import 'package:mishkat_almasabih/core/networking/ummah_api/ummah_api_endpoints.dart';

/// The five 99-Names endpoints of UmmahAPI, each answering with its raw
/// `data`.
///
/// Inputs are checked against the documented ranges before anything is
/// sent; a bad one throws an [ArgumentError], which the repository reports
/// as a failure.
class AsmaUlHusnaRemoteDataSource {
  static const int maxQueryLength = 100;

  final UmmahApiClient _client;

  AsmaUlHusnaRemoteDataSource(this._client);

  /// `GET /api/asma-ul-husna`: names[], titles, description, hadith.
  Future<Map<String, dynamic>> getAllNames() =>
      _client.getData(UmmahApiEndpoints.asmaUlHusna);

  /// `GET /api/asma-ul-husna/{number}`: name{}, context{position}.
  Future<Map<String, dynamic>> getName(int number) async {
    if (number < 1 || number > 99) {
      throw ArgumentError.value(number, 'number', 'Must be 1 to 99');
    }
    return _client.getData(UmmahApiEndpoints.asmaUlHusnaName(number));
  }

  /// `GET /api/asma-ul-husna/random`: name{}, context{dhikr_suggestion}.
  Future<Map<String, dynamic>> getRandomName() =>
      _client.getData(UmmahApiEndpoints.asmaUlHusnaRandom);

  /// `GET /api/asma-ul-husna/search?q=`: query, results[], count.
  Future<Map<String, dynamic>> searchNames(String query) async {
    final q = query.trim();
    if (q.isEmpty || q.length > maxQueryLength) {
      throw ArgumentError.value(query, 'query', 'Empty or too long');
    }
    return _client.getData(UmmahApiEndpoints.asmaUlHusnaSearch, query: {'q': q});
  }

  /// `GET /api/asma-ul-husna/daily/{day}`: day_name, names[], count,
  /// suggestion; [day] is 1 (Monday) to 7 (Sunday).
  Future<Map<String, dynamic>> getDailyNames(int day) async {
    if (day < 1 || day > 7) {
      throw ArgumentError.value(day, 'day', 'Must be 1 (Monday) to 7 (Sunday)');
    }
    return _client.getData(UmmahApiEndpoints.asmaUlHusnaDaily(day));
  }
}
