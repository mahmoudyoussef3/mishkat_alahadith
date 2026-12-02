import 'package:dio/dio.dart';
import 'package:mishkat_almasabih/core/networking/network_info.dart';

/// Reads lead-image addresses from Arabic Wikipedia's public API in one
/// request, however many reciters there are.
///
/// Wikimedia asks automated clients to identify themselves and refuses
/// (429) the ones that hammer it; hence the User-Agent, the single batched
/// call, and the long keep of its answer by the repository.
class ReciterPhotoRemoteDataSource {
  static const String baseUrl = 'https://ar.wikipedia.org';

  /// Wide enough for the largest avatar on a 3x screen, small enough to be
  /// a quick download.
  static const int thumbnailWidth = 480;

  final Dio _dio;
  final NetworkInfo _network;

  /// [dio] must be a client of its own: Wikimedia is a third party and must
  /// never see the app's session token.
  ReciterPhotoRemoteDataSource(this._dio, this._network);

  factory ReciterPhotoRemoteDataSource.create(NetworkInfo network) =>
      ReciterPhotoRemoteDataSource(
        Dio(
          BaseOptions(
            baseUrl: baseUrl,
            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 20),
            headers: const {
              'Accept': 'application/json',
              'User-Agent': 'MishkatAlAhadith/1.0 (Flutter; reciter photos)',
            },
          ),
        ),
        network,
      );

  /// The photo address of each article in [titles] that has one, by the
  /// title as it was asked for. Articles without a photo are absent.
  Future<Map<String, String>> thumbnails(List<String> titles) async {
    if (titles.isEmpty) return const {};
    await _network.ensureConnected();
    final response = await _dio.get<Object?>(
      '/w/api.php',
      queryParameters: {
        'action': 'query',
        'format': 'json',
        'redirects': 1,
        'prop': 'pageimages',
        'piprop': 'thumbnail',
        'pithumbsize': thumbnailWidth,
        'titles': titles.join('|'),
      },
    );
    return parse(response.data, titles);
  }

  /// Pairs each requested title with its page's thumbnail, following the
  /// API's own `normalized` and `redirects` rewrites of the title.
  static Map<String, String> parse(Object? body, List<String> requested) {
    final query = body is Map ? body['query'] : null;
    if (query is! Map) throw const FormatException('No query in answer');

    final rewrites = <String, String>{
      ..._rewrites(query['normalized']),
      ..._rewrites(query['redirects']),
    };
    final urlByTitle = <String, String>{};
    final pages = query['pages'];
    if (pages is Map) {
      for (final page in pages.values) {
        if (page is! Map) continue;
        final title = page['title'];
        final thumbnail = page['thumbnail'];
        final source = thumbnail is Map ? thumbnail['source'] : null;
        if (title is String && source is String && _isTrusted(source)) {
          urlByTitle[title] = source;
        }
      }
    }

    final result = <String, String>{};
    for (final title in requested) {
      var resolved = title;
      // normalized → redirects: at most two hops.
      for (var hop = 0; hop < 2; hop++) {
        resolved = rewrites[resolved] ?? resolved;
      }
      final url = urlByTitle[resolved];
      if (url != null) result[title] = url;
    }
    return result;
  }

  static Map<String, String> _rewrites(Object? list) => {
    if (list is List)
      for (final entry in list)
        if (entry is Map && entry['from'] is String && entry['to'] is String)
          entry['from'] as String: entry['to'] as String,
  };

  /// Only https addresses on Wikimedia are ever handed to the image loader.
  static bool _isTrusted(String url) {
    final uri = Uri.tryParse(url);
    return uri != null &&
        uri.scheme == 'https' &&
        (uri.host == 'wikimedia.org' || uri.host.endsWith('.wikimedia.org'));
  }
}
