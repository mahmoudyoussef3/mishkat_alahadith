import 'package:dio/dio.dart';
import 'package:mishkat_almasabih/core/networking/network_info.dart';
import 'package:mishkat_almasabih/core/networking/ummah_api/ummah_api_cache.dart';
import 'package:mishkat_almasabih/core/networking/ummah_api/ummah_api_fetcher.dart';

/// [UmmahApiCache] in memory, for tests that must not touch Hive.
class InMemoryUmmahApiCache implements UmmahApiCache {
  final Map<String, ({Map<String, dynamic> data, DateTime savedAt})> entries =
      {};
  DateTime Function() now;

  InMemoryUmmahApiCache({DateTime Function()? now})
    : now = now ?? DateTime.now;

  @override
  Future<({Map<String, dynamic> data, DateTime savedAt})?> read(
    String key,
  ) async => entries[key];

  @override
  Future<void> write(String key, Map<String, dynamic> data) async {
    entries[key] = (data: data, savedAt: now());
  }
}

/// A fetcher over an [InMemoryUmmahApiCache], for repository tests.
UmmahApiFetcher inMemoryFetcher({InMemoryUmmahApiCache? cache}) =>
    UmmahApiFetcher(cache ?? InMemoryUmmahApiCache());

class FakeNetworkInfo implements NetworkInfo {
  bool connected;

  FakeNetworkInfo({this.connected = true});

  @override
  Future<bool> get isConnected async => connected;
}

/// A connection that could not be made.
DioException offlineError([String path = '/x']) => DioException(
  requestOptions: RequestOptions(path: path),
  type: DioExceptionType.connectionError,
);

/// An answer with [code], such as UmmahAPI's 404 for "nothing known".
DioException statusError(int code, [String path = '/x']) => DioException(
  requestOptions: RequestOptions(path: path),
  response: Response(
    requestOptions: RequestOptions(path: path),
    statusCode: code,
  ),
  type: DioExceptionType.badResponse,
);
