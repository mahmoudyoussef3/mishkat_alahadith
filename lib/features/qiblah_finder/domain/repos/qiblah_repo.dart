import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/qiblah_readiness.dart';

/// UmmahAPI: ALREADY IMPLEMENTED here as a live compass (`flutter_qiblah`)
/// — the equivalent of `GET /api/qibla`. The bearing and distance from
/// UmmahAPI are shown in `features/prayer_timetable`.
abstract class QiblahRepo {
  Future<ApiResult<bool>> isSensorSupported();

  Future<ApiResult<QiblahLocationStatus>> getLocationStatus();

  Future<ApiResult<void>> requestPermissions();

  void dispose();
}
