import 'dart:async';
import 'dart:developer';

import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mishkat_almasabih/core/domain/entities/media_command.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../../domain/entities/hub_listening.dart';
import '../../domain/repos/quran_hub_repos.dart';
import '../datasources/quran_listen_player_datasource.dart';

class QuranListenPlayerRepoImpl implements QuranListenPlayerRepo {
  final QuranListenPlayerDataSource _player;

  QuranListenPlayerRepoImpl(this._player);

  @override
  Future<ApiResult<void>> play(
    List<ListenTrack> tracks, {
    required int startIndex,
    required bool loopEach,
    required ListenSpeed speed,
  }) {
    if (tracks.isEmpty || startIndex < 0 || startIndex >= tracks.length) {
      return Future.value(
        const ApiResult.failure(UnexpectedFailure(FailureMessages.audio)),
      );
    }
    return _guard(
      () => _player.playQueue(
        [for (final track in tracks) mediaItemOf(track)],
        initialIndex: startIndex,
        loopEach: loopEach,
        speed: speed.factor,
      ),
    );
  }

  @override
  Future<ApiResult<void>> pause() => _guard(_player.pause);

  @override
  Future<ApiResult<void>> resume() => _guard(_player.resume);

  @override
  Future<ApiResult<void>> standBy() => _guard(_player.standBy);

  @override
  Future<ApiResult<void>> stop() => _guard(_player.stop);

  @override
  Future<ApiResult<void>> skipTo(int index) =>
      _guard(() => _player.seekToIndex(index));

  @override
  Future<ApiResult<void>> seek(String url, Duration position) =>
      _guard(() => _player.seek(url, position));

  @override
  Future<ApiResult<void>> setSpeed(ListenSpeed speed) =>
      _guard(() => _player.setSpeed(speed.factor));

  @override
  ListenProgress? get progress => _player.progress;

  @override
  Stream<ListenPlayback> watch() {
    StreamSubscription<PlayerState>? states;
    StreamSubscription<int?>? indexes;
    StreamSubscription<PlayerException>? errors;
    late final StreamController<ListenPlayback> controller;
    PlayerState? lastState;
    int? lastEntry;
    ListenPlayback? lastSent;

    void send() {
      final state = lastState;
      if (state == null) return;
      final playback = ListenPlayback(
        status: statusOf(state),
        entry: lastEntry,
      );
      if (playback == lastSent) return;
      lastSent = playback;
      controller.add(playback);
    }

    void fail(Object error, [StackTrace? stackTrace]) {
      log('Quran hub player error', error: error, stackTrace: stackTrace);
      controller.addError(const UnexpectedFailure(FailureMessages.audio));
    }

    controller = StreamController(
      onListen: () {
        states = _player.playerStates.listen((state) {
          lastState = state;
          send();
        }, onError: fail);
        indexes = _player.currentIndexes.listen((entry) {
          lastEntry = entry;
          send();
        }, onError: fail);
        errors = _player.errors.listen(fail, onError: fail);
      },
      onCancel: () async {
        await states?.cancel();
        await indexes?.cancel();
        await errors?.cancel();
      },
    );
    return controller.stream;
  }

  @override
  Stream<ListenCommand> commands() => _player.commands.map(
    (command) => switch (command) {
      MediaCommand.play => ListenCommand.play,
      MediaCommand.pause => ListenCommand.pause,
      MediaCommand.next => ListenCommand.next,
      MediaCommand.previous => ListenCommand.previous,
      MediaCommand.stop => ListenCommand.stop,
    },
  );

  @override
  Stream<void> takenOver() => _player.takeovers;

  /// [track] as the system shows it outside the app: the surah by the
  /// reciter, with the ayah when it is played ayah by ayah.
  static MediaItem mediaItemOf(ListenTrack track) => MediaItem(
    id: track.url,
    title:
        track.ayah == null
            ? track.surahTitle
            : '${track.surahTitle} · الآية ${toArabicDigits('${track.ayah}')}',
    artist: track.reciter.displayName,
    album: 'القرآن الكريم',
  );

  static ListenStatus statusOf(PlayerState state) =>
      switch (state.processingState) {
        ProcessingState.idle => ListenStatus.idle,
        ProcessingState.loading ||
        ProcessingState.buffering => ListenStatus.loading,
        ProcessingState.ready =>
          state.playing ? ListenStatus.playing : ListenStatus.paused,
        ProcessingState.completed => ListenStatus.completed,
      };

  Future<ApiResult<void>> _guard(Future<void> Function() action) async {
    try {
      await action();
      return const ApiResult.success(null);
    } catch (error, stackTrace) {
      log('Quran hub player failed', error: error, stackTrace: stackTrace);
      return const ApiResult.failure(UnexpectedFailure(FailureMessages.audio));
    }
  }
}
