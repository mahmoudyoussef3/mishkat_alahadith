import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/hub_catalog.dart';

/// Portrait photos of the reciters. UmmahAPI carries none, so they come from
/// a free-licensed source and are kept on the device.
abstract class ReciterPhotosRepo {
  /// The photo address of every reciter in [reciters] that has one, by
  /// reciter id. A reciter with no photo is simply absent.
  Future<ApiResult<Map<int, String>>> getPhotoUrls(List<HubReciter> reciters);
}
