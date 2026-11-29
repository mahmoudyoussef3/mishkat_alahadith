import 'package:mishkat_almasabih/core/networking/ummah_api/ummah_api_client.dart';
import 'package:mishkat_almasabih/core/networking/ummah_api/ummah_api_endpoints.dart';

/// The four `/api/names` endpoints of UmmahAPI.
///
/// Arguments are checked against the documented ranges before anything is
/// sent; an out-of-range one throws an [ArgumentError].
class IslamicNamesRemoteDataSource {
  static const int firstId = 1;
  static const int lastId = 210;
  static const int maxPageLimit = 210;
  static const int maxSearchLimit = 50;
  static const Set<String> genders = {'male', 'female'};

  final UmmahApiClient _client;

  const IslamicNamesRemoteDataSource(this._client);

  /// `GET /api/names` — [gender] is `male`, `female` or null.
  Future<Map<String, dynamic>> getNames({
    String? gender,
    String? origin,
    int page = 1,
    int limit = 40,
  }) {
    _checkGender(gender);
    if (page < 1) throw RangeError.range(page, 1, null, 'page');
    RangeError.checkValueInInterval(limit, 1, maxPageLimit, 'limit');
    final trimmedOrigin = origin?.trim();
    return _client.getData(
      UmmahApiEndpoints.names,
      query: {
        'gender': gender,
        'origin':
            trimmedOrigin == null || trimmedOrigin.isEmpty
                ? null
                : trimmedOrigin,
        'page': page,
        'limit': limit,
      },
    );
  }

  /// `GET /api/names/search`.
  Future<Map<String, dynamic>> searchNames(String query, {int limit = 25}) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(query, 'query', 'must not be empty');
    }
    RangeError.checkValueInInterval(limit, 1, maxSearchLimit, 'limit');
    return _client.getData(
      UmmahApiEndpoints.namesSearch,
      query: {'q': trimmed, 'limit': limit},
    );
  }

  /// `GET /api/names/random` — [gender] is `male`, `female` or null.
  Future<Map<String, dynamic>> getRandomName({String? gender}) {
    _checkGender(gender);
    return _client.getData(
      UmmahApiEndpoints.namesRandom,
      query: {'gender': gender},
    );
  }

  /// `GET /api/names/{id}`.
  Future<Map<String, dynamic>> getName(int id) {
    RangeError.checkValueInInterval(id, firstId, lastId, 'id');
    return _client.getData(UmmahApiEndpoints.nameById(id));
  }

  static void _checkGender(String? gender) {
    if (gender != null && !genders.contains(gender)) {
      throw ArgumentError.value(gender, 'gender', 'must be male or female');
    }
  }
}
