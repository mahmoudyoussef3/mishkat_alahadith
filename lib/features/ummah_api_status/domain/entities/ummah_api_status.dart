/// UmmahAPI's health (`GET /api/health`).
class UmmahApiHealth {
  final bool healthy;
  final String status;
  final String version;
  final Duration uptime;
  final List<String> services;

  const UmmahApiHealth({
    required this.healthy,
    required this.status,
    required this.version,
    required this.uptime,
    required this.services,
  });
}

/// One rate-limit tier: so many requests in so many minutes.
class RateLimitTier {
  final int maxRequests;
  final int windowMinutes;
  final String description;

  const RateLimitTier({
    required this.maxRequests,
    required this.windowMinutes,
    required this.description,
  });
}

/// UmmahAPI's rate limits (`GET /api/limits`), without and with a key.
class UmmahApiLimits {
  final RateLimitTier anonymousGeneral;
  final RateLimitTier anonymousCalculations;
  final RateLimitTier keyedGeneral;
  final RateLimitTier keyedCalculations;
  final String note;

  const UmmahApiLimits({
    required this.anonymousGeneral,
    required this.anonymousCalculations,
    required this.keyedGeneral,
    required this.keyedCalculations,
    required this.note,
  });
}

/// The configured API key's request counts (`GET /api/usage`), by endpoint.
class UmmahApiUsage {
  final int totalRequests;
  final Map<String, int> byEndpoint;

  const UmmahApiUsage({required this.totalRequests, required this.byEndpoint});
}

/// Everything the status screen shows. [usage] is null when the build has
/// no API key, as the endpoint needs one.
class UmmahApiStatus {
  final UmmahApiHealth health;
  final UmmahApiLimits limits;
  final bool hasApiKey;
  final UmmahApiUsage? usage;

  const UmmahApiStatus({
    required this.health,
    required this.limits,
    required this.hasApiKey,
    this.usage,
  });
}
