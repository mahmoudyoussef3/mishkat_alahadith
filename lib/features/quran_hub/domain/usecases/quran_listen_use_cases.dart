import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/hub_audio.dart';
import '../entities/hub_catalog.dart';
import '../entities/hub_listening.dart';
import '../entities/surah_download.dart';
import '../repos/quran_hub_repos.dart';
import '../repos/surah_downloads_repo.dart';

/// The tracks to play for a surah: its one file, or its ayahs.
class ListenTracksOf {
  /// [audio] as [mode] plays it, from [fromAyah] when ayah by ayah. The
  /// whole surah plays from [savedUrl], its file on the device, when given.
  static ({List<ListenTrack> tracks, int startIndex}) build(
    SurahAudio audio,
    ListenMode mode, {
    int? fromAyah,
    String? savedUrl,
  }) {
    ListenTrack track(String url, {int? ayah}) => ListenTrack(
      surahNumber: audio.surahNumber,
      surahNameArabic: audio.surahNameArabic,
      surahNameEnglish: audio.surahNameEnglish,
      reciter: audio.reciter,
      url: url,
      ayah: ayah,
    );

    final fullSurahUrl = savedUrl ?? audio.fullSurahUrl;
    if (fullSurahUrl.isNotEmpty &&
        ((mode == ListenMode.surah && fromAyah == null) ||
            audio.ayahs.isEmpty)) {
      return (tracks: [track(fullSurahUrl)], startIndex: 0);
    }
    final tracks = [
      for (final ref in audio.ayahs) track(ref.url, ayah: ref.ayah),
    ];
    final start =
        fromAyah == null
            ? 0
            : audio.ayahs.indexWhere((a) => a.ayah == fromAyah);
    return (tracks: tracks, startIndex: start < 0 ? 0 : start);
  }

  /// [saved], the whole surah on the device, as [reciter] recited it.
  static ({List<ListenTrack> tracks, int startIndex}) saved(
    DownloadedSurah saved,
    HubReciter reciter,
  ) => (
    tracks: [
      ListenTrack(
        surahNumber: saved.surahNumber,
        surahNameArabic: saved.surahNameArabic,
        surahNameEnglish: saved.surahNameEnglish,
        reciter: reciter,
        url: saved.url,
      ),
    ],
    startIndex: 0,
  );
}

/// Fetches [surah] as [reciter] recited it and starts it on the player —
/// from the device when it was downloaded.
class StartListeningUseCase {
  final QuranHubRepo _repo;
  final QuranListenPlayerRepo _player;
  final SurahDownloadsRepo _downloads;

  StartListeningUseCase(this._repo, this._player, this._downloads);

  /// The tracks queued and the one playing first.
  Future<ApiResult<({List<ListenTrack> tracks, int startIndex})>> call(
    int surah, {
    required HubReciter reciter,
    required ListenMode mode,
    required ListenSpeed speed,
    required bool loopEach,
    int? fromAyah,
    bool Function()? isCurrent,
  }) async {
    final ({List<ListenTrack> tracks, int startIndex}) queued;
    switch (await _queue(surah, reciter, mode, fromAyah)) {
      case ApiSuccess(data: final value):
        queued = value;
      case ApiFailure(:final failure):
        return ApiResult.failure(failure);
    }
    if (isCurrent != null && !isCurrent()) {
      return const ApiResult.failure(UnexpectedFailure());
    }
    final played = await _player.play(
      queued.tracks,
      startIndex: queued.startIndex,
      loopEach: loopEach,
      speed: speed,
    );
    return switch (played) {
      ApiSuccess() => ApiResult.success(queued),
      ApiFailure(:final failure) => ApiResult.failure(failure),
    };
  }

  /// What to play of [surah]: its file on the device when it was
  /// downloaded and plays whole, else what the service streams.
  Future<ApiResult<({List<ListenTrack> tracks, int startIndex})>> _queue(
    int surah,
    HubReciter reciter,
    ListenMode mode,
    int? fromAyah,
  ) async {
    // A download that cannot be read is no reason not to stream the surah.
    final saved = switch (await _downloads.getDownload(surah, reciter.id)) {
      ApiSuccess(:final data) => data,
      ApiFailure() => null,
    };
    if (saved != null && mode == ListenMode.surah && fromAyah == null) {
      // Nothing to ask the network for.
      return ApiResult.success(ListenTracksOf.saved(saved, reciter));
    }
    return switch (await _repo.getSurahAudio(surah, reciter.id)) {
      // Offline while ayah by ayah: the whole surah on the device rather
      // than nothing.
      ApiFailure() when saved != null && fromAyah == null => ApiResult.success(
        ListenTracksOf.saved(saved, reciter),
      ),
      ApiFailure(:final failure) => ApiResult.failure(failure),
      ApiSuccess(:final data)
          when ((saved?.url ?? data.fullSurahUrl).isEmpty ||
                  fromAyah != null) &&
              data.ayahs.isEmpty =>
        const ApiResult.failure(
          UnexpectedFailure(FailureMessages.audioUnavailable),
        ),
      ApiSuccess(:final data) => ApiResult.success(
        ListenTracksOf.build(
          data,
          mode,
          fromAyah: fromAyah,
          savedUrl: saved?.url,
        ),
      ),
    };
  }
}

/// Plays tracks already known, such as one reciter's recording of an ayah.
class PlayListenTracksUseCase {
  final QuranListenPlayerRepo _player;

  PlayListenTracksUseCase(this._player);

  Future<ApiResult<void>> call(
    List<ListenTrack> tracks, {
    required int startIndex,
    required bool loopEach,
    required ListenSpeed speed,
  }) => _player.play(
    tracks,
    startIndex: startIndex,
    loopEach: loopEach,
    speed: speed,
  );
}

class PauseListeningUseCase {
  final QuranListenPlayerRepo _player;

  PauseListeningUseCase(this._player);

  Future<ApiResult<void>> call() => _player.pause();
}

class ResumeListeningUseCase {
  final QuranListenPlayerRepo _player;

  ResumeListeningUseCase(this._player);

  Future<ApiResult<void>> call() => _player.resume();
}

class StandByListeningUseCase {
  final QuranListenPlayerRepo _player;

  StandByListeningUseCase(this._player);

  Future<ApiResult<void>> call() => _player.standBy();
}

class StopListeningUseCase {
  final QuranListenPlayerRepo _player;

  StopListeningUseCase(this._player);

  Future<ApiResult<void>> call() => _player.stop();
}

class SkipListeningToUseCase {
  final QuranListenPlayerRepo _player;

  SkipListeningToUseCase(this._player);

  Future<ApiResult<void>> call(int index) => _player.skipTo(index);
}

class SeekListeningUseCase {
  final QuranListenPlayerRepo _player;

  SeekListeningUseCase(this._player);

  Future<ApiResult<void>> call(String url, Duration position) =>
      _player.seek(url, position);
}

class SetListeningSpeedUseCase {
  final QuranListenPlayerRepo _player;

  SetListeningSpeedUseCase(this._player);

  Future<ApiResult<void>> call(ListenSpeed speed) => _player.setSpeed(speed);
}

/// The player's status, its controls used outside the app, its takeovers
/// by the rest of the app, and its progress.
class WatchListeningUseCase {
  final QuranListenPlayerRepo _player;

  WatchListeningUseCase(this._player);

  Stream<ListenPlayback> playback() => _player.watch();

  Stream<ListenCommand> commands() => _player.commands();

  Stream<void> takenOver() => _player.takenOver();

  ListenProgress? get progress => _player.progress;
}
