import 'dart:developer';

import '../../errors/failures.dart';
import '../api_error_handler.dart';
import '../api_result.dart';
import 'ummah_api_cache.dart';

/// How an UmmahAPI read uses the answers kept on the device.
enum UmmahCachePolicy {
  /// A kept answer younger than the read's max age is used without asking;
  /// for fixed data — surahs, tafsir, the 99 names.
  cacheFirst,

  /// Always asks first, the kept answer only standing in when the service
  /// cannot be reached; for data that changes — prices, today's date.
  networkFirst,

  /// Never kept; for answers that must be fresh or are random by design.
  networkOnly,
}

/// Runs an UmmahAPI request through [UmmahApiCache] and maps the outcome to
/// an [ApiResult]: the data layer's boundary, where exceptions become
/// typed failures.
///
/// Offline, or while the service is down, the last answer kept under the
/// key is served however old it is. A refusal (a 4xx other than 408) is
/// passed on as it is: it is an answer, and an old copy would hide it.
class UmmahApiFetcher {
  final UmmahApiCache _cache;
  final DateTime Function() _now;

  UmmahApiFetcher(this._cache, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  /// [request]'s answer read by [parse]. [cacheKey] names the answer on the
  /// device and must change with every parameter that changes it.
  Future<ApiResult<E>> fetch<E>({
    required String cacheKey,
    required Future<Map<String, dynamic>> Function() request,
    required E Function(Map<String, dynamic> json) parse,
    UmmahCachePolicy policy = UmmahCachePolicy.cacheFirst,
    Duration maxAge = const Duration(days: 30),
  }) async {
    if (policy == UmmahCachePolicy.networkOnly) {
      return guardApiCall(() async => parse(await request()));
    }

    if (policy == UmmahCachePolicy.cacheFirst) {
      final kept = await _cache.read(cacheKey);
      if (kept != null && _now().difference(kept.savedAt) < maxAge) {
        final entity = _tryParse(kept.data, parse, cacheKey);
        if (entity != null) return ApiResult.success(entity.value);
      }
    }

    try {
      final json = await request();
      // Read before it is kept, so an answer that cannot be read never
      // replaces one that can.
      final entity = parse(json);
      await _cache.write(cacheKey, json);
      return ApiResult.success(entity);
    } catch (error, stackTrace) {
      log('UmmahAPI "$cacheKey" failed', error: error, stackTrace: stackTrace);
      final failure = ErrorHandler.toFailure(error);
      if (!isOutage(failure)) return ApiResult.failure(failure);
      final kept = await _cache.read(cacheKey);
      final stale = kept == null ? null : _tryParse(kept.data, parse, cacheKey);
      if (stale == null) return ApiResult.failure(failure);
      log('📦 Served kept UmmahAPI "$cacheKey" after: $failure');
      return ApiResult.success(stale.value);
    }
  }

  /// Whether [failure] means the service could not answer, rather than that
  /// it refused: only then is a kept answer served instead.
  static bool isOutage(Failure failure) => switch (failure) {
    UnauthorizedFailure() => false,
    ServerFailure(statusCode: 408) => true,
    ServerFailure(:final statusCode?)
        when statusCode >= 400 && statusCode < 500 =>
      false,
    _ => true,
  };

  /// A one-field record, so a parsed null is told apart from a failure.
  static ({E value})? _tryParse<E>(
    Map<String, dynamic> json,
    E Function(Map<String, dynamic>) parse,
    String key,
  ) {
    try {
      return (value: parse(json));
    } catch (error, stackTrace) {
      log('Kept UmmahAPI "$key" unreadable', error: error, stackTrace: stackTrace);
      return null;
    }
  }
}
