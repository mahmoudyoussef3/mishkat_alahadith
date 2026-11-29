import 'package:dio/dio.dart';

import '../network_info.dart';
import 'ummah_api_endpoints.dart';

/// An UmmahAPI answer the client could not read.
class UmmahApiFormatException implements Exception {
  final String path;

  const UmmahApiFormatException(this.path);

  @override
  String toString() => 'UmmahApiFormatException: unreadable answer of $path';
}

/// The one client every UmmahAPI feature talks through.
///
/// Answers come as `{success: true, data: {...}}`; [getData] and [postData]
/// hand back that `data`. A refusal (`{success: false, error, message}`)
/// arrives as a [DioException] carrying the status code, which
/// `ErrorHandler.toFailure` turns into a `ServerFailure`.
///
/// The API needs no key. When one is configured at build time
/// (`--dart-define=UMMAH_API_KEY=umh_…`) it is sent as the `X-API-Key`
/// header for the higher rate limits — never hard-coded, never logged.
class UmmahApiClient {
  /// Optional; empty when the build configures none.
  static const String configuredApiKey = String.fromEnvironment(
    'UMMAH_API_KEY',
  );

  final Dio _dio;
  final NetworkInfo _network;
  final String _apiKey;

  /// [_dio] must be a client of its own, with no interceptors that log
  /// headers and no app session token: UmmahAPI is a third party.
  UmmahApiClient(this._dio, this._network, {String apiKey = configuredApiKey})
    : _apiKey = apiKey;

  /// A client configured for UmmahAPI.
  factory UmmahApiClient.create(NetworkInfo network) => UmmahApiClient(
    Dio(
      BaseOptions(
        baseUrl: UmmahApiEndpoints.baseUrl,
        connectTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(seconds: 45),
        headers: const {'Accept': 'application/json'},
      ),
    ),
    network,
  );

  bool get hasApiKey => _apiKey.isNotEmpty;

  /// The `data` of a GET to [path].
  Future<Map<String, dynamic>> getData(
    String path, {
    Map<String, Object?>? query,
  }) async {
    final body = await getBody(path, query: query);
    return _dataOf(body, path);
  }

  /// The whole body of a GET to [path], for the few endpoints (`/health`,
  /// `/limits`) that answer without the `data` envelope.
  Future<Map<String, dynamic>> getBody(
    String path, {
    Map<String, Object?>? query,
  }) async {
    await _network.ensureConnected();
    final response = await _dio.get<Object?>(
      path,
      queryParameters: _clean(query),
      options: _options,
    );
    return _bodyOf(response.data, path);
  }

  /// The `data` of a POST of [body] to [path].
  Future<Map<String, dynamic>> postData(
    String path, {
    required Map<String, Object?> body,
  }) async {
    await _network.ensureConnected();
    final response = await _dio.post<Object?>(
      path,
      data: _clean(body),
      options: _options,
    );
    return _dataOf(_bodyOf(response.data, path), path);
  }

  Options? get _options =>
      hasApiKey ? Options(headers: {'X-API-Key': _apiKey}) : null;

  /// Drops the null entries, so optional parameters are left out rather
  /// than sent empty.
  static Map<String, Object?>? _clean(Map<String, Object?>? map) =>
      map == null ? null : {
        for (final MapEntry(:key, :value) in map.entries)
          if (value != null) key: value,
      };

  static Map<String, dynamic> _bodyOf(Object? body, String path) =>
      switch (body) {
        final Map<String, dynamic> map when map['success'] != false => map,
        _ => throw UmmahApiFormatException(path),
      };

  static Map<String, dynamic> _dataOf(Map<String, dynamic> body, String path) =>
      switch (body['data']) {
        final Map<String, dynamic> data => data,
        _ => throw UmmahApiFormatException(path),
      };
}
