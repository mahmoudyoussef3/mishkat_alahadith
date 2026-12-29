import 'package:mishkat_almasabih/core/networking/ummah_api/ummah_api_client.dart';
import 'package:mishkat_almasabih/core/networking/ummah_api/ummah_api_endpoints.dart';

/// The dua endpoints of UmmahAPI the app reads, each answering with its raw
/// `data`.
///
/// Inputs are checked before anything is sent; a bad one throws an
/// [ArgumentError], which the repository reports as a failure.
class DuasRemoteDataSource {
  final UmmahApiClient _client;

  DuasRemoteDataSource(this._client);

  /// `GET /api/duas`: total, categories[], duas[].
  Future<Map<String, dynamic>> getAllDuas() =>
      _client.getData(UmmahApiEndpoints.duas);

  /// `GET /api/duas/categories`: total, categories[].
  Future<Map<String, dynamic>> getCategories() =>
      _client.getData(UmmahApiEndpoints.duaCategories);

  /// `GET /api/duas/random`: one dua with category_info and total_duas.
  Future<Map<String, dynamic>> getRandomDua() =>
      _client.getData(UmmahApiEndpoints.duaRandom);

  /// `GET /api/duas/category/{category}`: category{}, total, duas[]. The
  /// path builder refuses an id that is not a plain key.
  Future<Map<String, dynamic>> getCategoryDuas(String categoryId) async =>
      _client.getData(UmmahApiEndpoints.duaCategory(categoryId));

  /// `GET /api/duas/{id}`: one dua with category_info.
  Future<Map<String, dynamic>> getDua(int id) async {
    if (id < 1) throw ArgumentError.value(id, 'id', 'Dua ids start at 1');
    return _client.getData(UmmahApiEndpoints.duaById(id));
  }
}
