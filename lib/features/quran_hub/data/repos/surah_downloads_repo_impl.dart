import 'dart:developer';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_error_handler.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../../domain/entities/hub_audio.dart';
import '../../domain/entities/surah_download.dart';
import '../../domain/repos/surah_downloads_repo.dart';
import '../datasources/surah_downloads_local_datasource.dart';

class SurahDownloadsRepoImpl implements SurahDownloadsRepo {
  /// errno for a full disk, the same on Android and iOS.
  static const int _noSpace = 28;

  final SurahDownloadsLocalDataSource _local;

  SurahDownloadsRepoImpl(this._local);

  @override
  Future<ApiResult<List<DownloadedSurah>>> getDownloads() => _guard(
    () async => [for (final model in await _local.list()) model.toEntity()],
  );

  @override
  Future<ApiResult<DownloadedSurah?>> getDownload(int surah, int reciterId) =>
      _guard(() async => (await _local.find(surah, reciterId))?.toEntity());

  @override
  Future<ApiResult<DownloadedSurah>> download(
    SurahAudio audio, {
    void Function(double? fraction)? onProgress,
    bool Function()? isCancelled,
  }) async {
    try {
      final model = await _local.download(
        surah: audio.surahNumber,
        reciterId: audio.reciter.id,
        nameArabic: audio.surahNameArabic,
        nameEnglish: audio.surahNameEnglish,
        url: audio.fullSurahUrl,
        onProgress:
            onProgress == null
                ? null
                : (received, total) =>
                    onProgress(total > 0 ? received / total : null),
        isCancelled: isCancelled,
      );
      return ApiResult.success(model.toEntity());
    } catch (error, stackTrace) {
      log('Surah download failed', error: error, stackTrace: stackTrace);
      return ApiResult.failure(_failureOf(error));
    }
  }

  @override
  ApiResult<void> cancel(int surah, int reciterId) {
    _local.cancel(surah, reciterId);
    return const ApiResult.success(null);
  }

  @override
  Future<ApiResult<void>> delete(int surah, int reciterId) =>
      _guard(() => _local.delete(surah, reciterId));

  /// What a download failing with [error] means for the listener. Dio
  /// hands on what went wrong writing the file wrapped in its own error.
  static Failure _failureOf(Object error) => switch (error) {
    ArgumentError() => const UnexpectedFailure(
      FailureMessages.audioUnavailable,
    ),
    FileSystemException(:final osError) ||
    DioException(
      error: FileSystemException(:final osError),
    ) => UnexpectedFailure(
      osError?.errorCode == _noSpace
          ? FailureMessages.storageFull
          : FailureMessages.audioDownload,
    ),
    _ => switch (ErrorHandler.toFailure(error)) {
      final NetworkFailure failure => failure,
      _ => const UnexpectedFailure(FailureMessages.audioDownload),
    },
  };

  Future<ApiResult<T>> _guard<T>(Future<T> Function() action) async {
    try {
      return ApiResult.success(await action());
    } catch (error, stackTrace) {
      log('Surah downloads failed', error: error, stackTrace: stackTrace);
      return const ApiResult.failure(CacheFailure());
    }
  }
}
