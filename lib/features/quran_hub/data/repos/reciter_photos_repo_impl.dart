import 'dart:developer';

import 'package:mishkat_almasabih/core/networking/api_error_handler.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../../domain/entities/hub_catalog.dart';
import '../../domain/repos/reciter_photos_repo.dart';
import '../datasources/reciter_photo_local_datasource.dart';
import '../datasources/reciter_photo_remote_datasource.dart';
import '../reciter_photo_sources.dart';

/// [ReciterPhotosRepo] over Wikipedia. A reciter's photo hardly ever
/// changes, so the addresses are kept for [maxAge] and read from the device
/// first; when a refresh fails the old addresses still serve, however old.
class ReciterPhotosRepoImpl implements ReciterPhotosRepo {
  static const Duration maxAge = Duration(days: 30);

  final ReciterPhotoRemoteDataSource _remote;
  final ReciterPhotoLocalDataSource _local;
  final DateTime Function() _now;

  ReciterPhotosRepoImpl(this._remote, this._local, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  @override
  Future<ApiResult<Map<int, String>>> getPhotoUrls(
    List<HubReciter> reciters,
  ) async {
    final titleOf = {
      for (final r in reciters) r.id: ReciterPhotoSources.titleOf(r.name),
    };
    final wanted =
        {
          for (final title in titleOf.values)
            if (title != null) title,
        }.toList();

    final cached = await _readCache();
    final fresh = cached != null && _now().difference(cached.savedAt) < maxAge;
    // Fresh enough, and every title already asked for: no request. A
    // photo-less reciter is not retried until the keep runs out.
    if (cached != null && fresh && _hasAskedFor(cached, wanted)) {
      return ApiResult.success(_byReciter(titleOf, cached.urls));
    }

    try {
      final urls = await _remote.thumbnails(wanted);
      await _saveCache(urls, wanted);
      return ApiResult.success(_byReciter(titleOf, urls));
    } catch (error, stackTrace) {
      log(
        'Fetching reciter photos failed',
        error: error,
        stackTrace: stackTrace,
      );
      if (cached != null) {
        return ApiResult.success(_byReciter(titleOf, cached.urls));
      }
      return ApiResult.failure(ErrorHandler.toFailure(error));
    }
  }

  /// The keep records which titles were asked for, so a photo-less one does
  /// not make every launch ask again.
  bool _hasAskedFor(CachedReciterPhotos cached, List<String> wanted) =>
      wanted.every(
        (title) =>
            cached.urls.containsKey(title) ||
            cached.urls.containsKey('$_missingPrefix$title'),
      );

  static const String _missingPrefix = '!';

  Future<CachedReciterPhotos?> _readCache() async {
    try {
      return await _local.read();
    } catch (error, stackTrace) {
      log(
        'Reading reciter photos failed',
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  Future<void> _saveCache(Map<String, String> urls, List<String> wanted) async {
    try {
      await _local.write({
        ...urls,
        for (final title in wanted)
          if (!urls.containsKey(title)) '$_missingPrefix$title': '',
      }, now: _now());
    } catch (error, stackTrace) {
      // Not being able to keep them costs a request next time, no more.
      log(
        'Keeping reciter photos failed',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  static Map<int, String> _byReciter(
    Map<int, String?> titleOf,
    Map<String, String> urls,
  ) => {
    for (final entry in titleOf.entries)
      if (entry.value != null && urls[entry.value] != null)
        entry.key: urls[entry.value]!,
  };
}
