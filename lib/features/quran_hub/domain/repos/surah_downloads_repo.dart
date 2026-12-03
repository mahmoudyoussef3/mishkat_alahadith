import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/hub_audio.dart';
import '../entities/surah_download.dart';

/// Whole-surah recitations kept on the device, to listen to offline.
abstract class SurahDownloadsRepo {
  /// Every recitation on the device.
  Future<ApiResult<List<DownloadedSurah>>> getDownloads();

  /// [surah] by [reciterId] on the device; null when it is not there.
  Future<ApiResult<DownloadedSurah?>> getDownload(int surah, int reciterId);

  /// Saves [audio]'s whole-surah file on the device, telling [onProgress]
  /// how much has arrived, 0‥1, or null while its size is unknown. Fails
  /// without starting when [isCancelled] says it was called off meanwhile.
  Future<ApiResult<DownloadedSurah>> download(
    SurahAudio audio, {
    void Function(double? fraction)? onProgress,
    bool Function()? isCancelled,
  });

  /// Abandons the download of [surah] by [reciterId], if one is under way;
  /// it then fails, leaving nothing on the device.
  ApiResult<void> cancel(int surah, int reciterId);

  /// Removes [surah] by [reciterId] from the device.
  Future<ApiResult<void>> delete(int surah, int reciterId);
}
