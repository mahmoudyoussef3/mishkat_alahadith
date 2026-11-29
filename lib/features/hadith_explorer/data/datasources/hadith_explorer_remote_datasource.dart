import 'package:mishkat_almasabih/core/networking/ummah_api/ummah_api_client.dart';
import 'package:mishkat_almasabih/core/networking/ummah_api/ummah_api_endpoints.dart';

import '../../domain/entities/hadith_collection_keys.dart';

/// UmmahAPI's hadith endpoints, one method each, answering with the raw
/// `data` of the envelope.
///
/// Inputs are checked against the documented ranges before anything is
/// sent; a bad one fails with an [ArgumentError].
class HadithExplorerRemoteDataSource {
  static const int maxSearchLimit = 100;
  static const int maxPageLimit = 100;

  final UmmahApiClient _client;

  HadithExplorerRemoteDataSource(this._client);

  /// `GET /api/hadith/collections`.
  Future<Map<String, dynamic>> getCollections() =>
      _client.getData(UmmahApiEndpoints.hadithCollections);

  /// `GET /api/hadith/random?collection=`.
  Future<Map<String, dynamic>> getRandom({String? collection}) async {
    if (collection != null) _checkCollection(collection);
    return _client.getData(
      UmmahApiEndpoints.hadithRandom,
      query: {'collection': collection},
    );
  }

  /// `GET /api/hadith/search?q=&collection=&limit=`.
  Future<Map<String, dynamic>> search({
    required String query,
    String? collection,
    int limit = 25,
  }) async {
    final text = query.trim();
    if (text.isEmpty) {
      throw ArgumentError.value(query, 'query', 'Empty search');
    }
    if (collection != null) _checkCollection(collection);
    _checkRange(limit, 'limit', 1, maxSearchLimit);
    return _client.getData(
      UmmahApiEndpoints.hadithSearch,
      query: {'q': text, 'collection': collection, 'limit': limit},
    );
  }

  /// `GET /api/hadith/{collection}?page=&limit=`.
  Future<Map<String, dynamic>> getCollectionPage({
    required String collection,
    required int page,
    required int limit,
  }) async {
    _checkCollection(collection);
    if (page < 1) throw RangeError.range(page, 1, null, 'page');
    _checkRange(limit, 'limit', 1, maxPageLimit);
    return _client.getData(
      UmmahApiEndpoints.hadithCollection(collection),
      query: {'page': page, 'limit': limit},
    );
  }

  /// `GET /api/hadith/{collection}/{number}`; [number] may be decimal.
  Future<Map<String, dynamic>> getHadith({
    required String collection,
    required String number,
  }) async {
    _checkCollection(collection);
    return _client.getData(
      UmmahApiEndpoints.hadithByNumber(collection, number),
    );
  }

  static void _checkCollection(String collection) {
    if (!HadithCollectionKeys.isKnown(collection)) {
      throw ArgumentError.value(collection, 'collection', 'Unknown collection');
    }
  }

  static void _checkRange(int value, String name, int min, int max) =>
      RangeError.checkValueInInterval(value, min, max, name);
}
