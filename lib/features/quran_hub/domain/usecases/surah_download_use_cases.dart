import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/surah_download.dart';
import '../repos/quran_hub_repos.dart';
import '../repos/surah_downloads_repo.dart';

class GetDownloadedSurahsUseCase {
  final SurahDownloadsRepo _downloads;

  GetDownloadedSurahsUseCase(this._downloads);

  Future<ApiResult<List<DownloadedSurah>>> call() => _downloads.getDownloads();
}

/// Finds where [surah] by [reciterId] is recorded whole, and saves that file
/// on the device.
class DownloadSurahUseCase {
  final QuranHubRepo _hub;
  final SurahDownloadsRepo _downloads;

  DownloadSurahUseCase(this._hub, this._downloads);

  /// [isCancelled] says whether the download was called off: it can be
  /// before there is a file to stop, while the surah is still being found.
  Future<ApiResult<DownloadedSurah>> call(
    int surah,
    int reciterId, {
    void Function(double? fraction)? onProgress,
    bool Function()? isCancelled,
  }) async {
    final audio = await _hub.getSurahAudio(surah, reciterId);
    switch (audio) {
      case ApiFailure(:final failure):
        return ApiResult.failure(failure);
      case ApiSuccess() when isCancelled?.call() ?? false:
        return const ApiResult.failure(UnexpectedFailure());
      case ApiSuccess(:final data) when data.fullSurahUrl.isEmpty:
        // Only recorded ayah by ayah: there is no one file to keep.
        return const ApiResult.failure(
          UnexpectedFailure(FailureMessages.audioUnavailable),
        );
      case ApiSuccess(:final data):
        return _downloads.download(
          data,
          onProgress: onProgress,
          isCancelled: isCancelled,
        );
    }
  }
}

class CancelSurahDownloadUseCase {
  final SurahDownloadsRepo _downloads;

  CancelSurahDownloadUseCase(this._downloads);

  ApiResult<void> call(int surah, int reciterId) =>
      _downloads.cancel(surah, reciterId);
}

class DeleteSurahDownloadUseCase {
  final SurahDownloadsRepo _downloads;

  DeleteSurahDownloadUseCase(this._downloads);

  Future<ApiResult<void>> call(int surah, int reciterId) =>
      _downloads.delete(surah, reciterId);
}
