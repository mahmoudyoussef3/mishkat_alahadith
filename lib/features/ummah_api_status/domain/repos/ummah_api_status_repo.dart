import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/ummah_api_status.dart';

/// The service the UmmahAPI features read from: its health, its limits,
/// and the app's usage when an API key is configured.
abstract class UmmahApiStatusRepo {
  bool get hasApiKey;

  Future<ApiResult<UmmahApiHealth>> getHealth();

  Future<ApiResult<UmmahApiLimits>> getLimits();

  /// Fails when no API key is configured.
  Future<ApiResult<UmmahApiUsage>> getUsage();
}
