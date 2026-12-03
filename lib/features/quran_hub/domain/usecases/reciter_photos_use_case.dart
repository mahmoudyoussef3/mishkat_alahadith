import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/reciter_portrait.dart';
import '../repos/quran_hub_repos.dart';
import '../repos/reciter_photos_repo.dart';

/// The available portraits in the hub's catalogue,
/// by reciter id.
class GetReciterPhotosUseCase {
  final QuranHubRepo _hub;
  final ReciterPhotosRepo _photos;

  GetReciterPhotosUseCase(this._hub, this._photos);

  Future<ApiResult<Map<int, ReciterPortrait>>> call() async {
    final reciters = await _hub.getReciters();
    return switch (reciters) {
      ApiSuccess(:final data) => ApiResult.success(_photos.getPortraits(data)),
      ApiFailure(:final failure) => ApiResult.failure(failure),
    };
  }
}
