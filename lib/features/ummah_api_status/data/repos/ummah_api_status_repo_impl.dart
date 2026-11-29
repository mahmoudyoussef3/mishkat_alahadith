import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/core/networking/ummah_api/json_read.dart';
import 'package:mishkat_almasabih/core/networking/ummah_api/ummah_api_fetcher.dart';

import '../../domain/entities/ummah_api_status.dart';
import '../../domain/repos/ummah_api_status_repo.dart';
import '../datasources/ummah_api_status_remote_datasource.dart';

class UmmahApiStatusRepoImpl implements UmmahApiStatusRepo {
  final UmmahApiStatusRemoteDataSource _remote;
  final UmmahApiFetcher _fetcher;

  UmmahApiStatusRepoImpl(this._remote, this._fetcher);

  @override
  bool get hasApiKey => _remote.hasApiKey;

  @override
  Future<ApiResult<UmmahApiHealth>> getHealth() => _fetcher.fetch(
    cacheKey: 'status/health',
    request: _remote.health,
    parse: parseHealth,
    policy: UmmahCachePolicy.networkOnly,
  );

  @override
  Future<ApiResult<UmmahApiLimits>> getLimits() => _fetcher.fetch(
    cacheKey: 'status/limits',
    request: _remote.limits,
    parse: parseLimits,
    maxAge: const Duration(days: 1),
  );

  @override
  Future<ApiResult<UmmahApiUsage>> getUsage() => _fetcher.fetch(
    cacheKey: 'status/usage',
    request: _remote.usage,
    parse: parseUsage,
    policy: UmmahCachePolicy.networkOnly,
  );

  static UmmahApiHealth parseHealth(Map<String, dynamic> json) {
    final status = json.stringOr('status', 'unknown');
    return UmmahApiHealth(
      healthy: status.toLowerCase() == 'healthy',
      status: status,
      version: json.stringOr('version'),
      uptime: Duration(
        milliseconds: ((json.doubleOrNull('uptime') ?? 0) * 1000).round(),
      ),
      services: json.strings('services'),
    );
  }

  static UmmahApiLimits parseLimits(Map<String, dynamic> json) {
    RateLimitTier tier(Map<String, dynamic>? group, String key) {
      final t = group?.objectOrNull(key) ?? const <String, dynamic>{};
      return RateLimitTier(
        maxRequests: t.intOrNull('max_requests') ?? 0,
        windowMinutes: t.intOrNull('window_minutes') ?? 0,
        description: t.stringOr('description'),
      );
    }

    final anonymous = json.objectOrNull('anonymous');
    final keyed = json.objectOrNull('with_api_key');
    if (anonymous == null) throw const FormatException('No limits');
    return UmmahApiLimits(
      anonymousGeneral: tier(anonymous, 'general'),
      anonymousCalculations: tier(anonymous, 'calculations'),
      keyedGeneral: tier(keyed, 'general'),
      keyedCalculations: tier(keyed, 'calculations'),
      note: json.stringOr('note'),
    );
  }

  /// The usage answer's exact shape is undocumented; the counts are read
  /// leniently from `data.by_endpoint` / `endpoints` maps of numbers.
  static UmmahApiUsage parseUsage(Map<String, dynamic> json) {
    final data = json.objectOrNull('data') ?? json;
    final byEndpoint = <String, int>{};
    for (final key in const ['by_endpoint', 'endpoints', 'requests_by_endpoint']) {
      final map = data.objectOrNull(key);
      if (map == null) continue;
      for (final MapEntry(:key, :value) in map.entries) {
        if (value is num) byEndpoint[key] = value.toInt();
      }
    }
    final total =
        data.intOrNull('total_requests') ??
        data.intOrNull('total') ??
        byEndpoint.values.fold<int>(0, (a, b) => a + b);
    return UmmahApiUsage(totalRequests: total, byEndpoint: byEndpoint);
  }
}
