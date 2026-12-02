import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../repos/quran_hub_repos.dart';
import '../repos/reciter_photos_repo.dart';

/// The photo address of every reciter of the hub's catalogue that has one,
/// by reciter id.
class GetReciterPhotosUseCase {
  final QuranHubRepo _hub;
  final ReciterPhotosRepo _photos;

  GetReciterPhotosUseCase(this._hub, this._photos);

  Future<ApiResult<Map<int, String>>> call() async {
    final reciters = await _hub.getReciters();
    return switch (reciters) {
      ApiSuccess(:final data) => _photos.getPhotoUrls(data),
      ApiFailure(:final failure) => ApiResult.failure(failure),
    };
  }
}
