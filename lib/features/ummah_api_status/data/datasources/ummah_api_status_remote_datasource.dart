import 'package:mishkat_almasabih/core/networking/ummah_api/ummah_api_client.dart';
import 'package:mishkat_almasabih/core/networking/ummah_api/ummah_api_endpoints.dart';

/// UmmahAPI's "API Key & Usage" endpoints.
class UmmahApiStatusRemoteDataSource {
  final UmmahApiClient _client;
  final String _apiKey;

  UmmahApiStatusRemoteDataSource(
    this._client, {
    String apiKey = UmmahApiClient.configuredApiKey,
  }) : _apiKey = apiKey;

  bool get hasApiKey => _apiKey.isNotEmpty;

  /// Answers without the `data` envelope.
  Future<Map<String, dynamic>> health() =>
      _client.getBody(UmmahApiEndpoints.health);

  /// Answers without the `data` envelope.
  Future<Map<String, dynamic>> limits() =>
      _client.getBody(UmmahApiEndpoints.limits);

  /// The endpoint takes the key as a query parameter.
  Future<Map<String, dynamic>> usage() {
    if (!hasApiKey) throw StateError('No UmmahAPI key configured');
    return _client.getBody(
      UmmahApiEndpoints.usage,
      query: {'apikey': _apiKey},
    );
  }
}
