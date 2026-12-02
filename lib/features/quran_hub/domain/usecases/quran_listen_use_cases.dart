import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/hub_audio.dart';
import '../entities/hub_catalog.dart';
import '../entities/hub_listening.dart';
import '../repos/quran_hub_repos.dart';

/// The tracks to play for a surah: its one file, or its ayahs.
class ListenTracksOf {
  /// [audio] as [mode] plays it, from [fromAyah] when ayah by ayah.
  static ({List<ListenTrack> tracks, int startIndex}) build(
    SurahAudio audio,
    ListenMode mode, {
    int? fromAyah,
  }) {
    ListenTrack track(String url, {int? ayah}) => ListenTrack(
      surahNumber: audio.surahNumber,
      surahNameArabic: audio.surahNameArabic,
      surahNameEnglish: audio.surahNameEnglish,
      reciter: audio.reciter,
      url: url,
      ayah: ayah,
    );

    if (audio.fullSurahUrl.isNotEmpty &&
        ((mode == ListenMode.surah && fromAyah == null) ||
            audio.ayahs.isEmpty)) {
      return (tracks: [track(audio.fullSurahUrl)], startIndex: 0);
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
}

/// Fetches [surah] as [reciter] recited it and starts it on the player.
class StartListeningUseCase {
  final QuranHubRepo _repo;
  final QuranListenPlayerRepo _player;

  StartListeningUseCase(this._repo, this._player);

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
    final audio = await _repo.getSurahAudio(surah, reciter.id);
    final SurahAudio data;
    switch (audio) {
      case ApiSuccess(data: final value):
        data = value;
      case ApiFailure(:final failure):
        return ApiResult.failure(failure);
    }
    if ((data.fullSurahUrl.isEmpty || fromAyah != null) && data.ayahs.isEmpty) {
      return const ApiResult.failure(
        UnexpectedFailure(FailureMessages.audioUnavailable),
      );
    }
    final queued = ListenTracksOf.build(data, mode, fromAyah: fromAyah);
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
