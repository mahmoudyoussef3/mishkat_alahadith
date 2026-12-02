import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../../../domain/entities/hub_catalog.dart';
import '../../../domain/entities/hub_listening.dart';
import '../../../domain/services/listen_queue.dart';
import '../../../domain/usecases/quran_hub_preferences_use_cases.dart';
import '../../../domain/usecases/quran_listen_use_cases.dart';

part 'quran_listen_state.dart';

/// The Quran hub's listening, Quranify-style: whole surahs from the
/// UmmahAPI reciters, one after another, with shuffle, repeat and speed.
///
/// App-wide, like the mushaf's recitation: what plays goes on from screen
/// to screen on the mini player. It shares the app's one player with the
/// mushaf and the azkar; when either takes it, listening ends here.
class QuranListenCubit extends Cubit<QuranListenState> {
  /// Skipping back this far into a surah restarts it instead of going to
  /// the one before, as music players do.
  static const Duration restartThreshold = Duration(seconds: 4);

  final GetListenPreferencesUseCase _getPreferences;
  final SaveListenPreferencesUseCase _savePreferences;
  final ToggleFavoriteSurahUseCase _toggleFavorite;
  final StartListeningUseCase _start;
  final PlayListenTracksUseCase _playTracks;
  final PauseListeningUseCase _pause;
  final ResumeListeningUseCase _resume;
  final StandByListeningUseCase _standBy;
  final StopListeningUseCase _stop;
  final SkipListeningToUseCase _skipTo;
  final SeekListeningUseCase _seek;
  final SetListeningSpeedUseCase _setSpeed;
  final WatchListeningUseCase _watch;

  StreamSubscription<ListenPlayback>? _playback;
  StreamSubscription<ListenCommand>? _commands;
  StreamSubscription<void>? _takeovers;
  Future<void>? _preferencesLoad;

  /// The surahs as queued, before any shuffle.
  List<int> _ordered = const [];

  Timer? _sleepTimer;
  DateTime? _sleepEndsAt;

  /// Whether one ayah is played on its own, to be played once whatever the
  /// repeat setting.
  bool _previewing = false;

  /// Counts starts, so only the latest one's outcome is shown.
  int _starts = 0;

  QuranListenCubit(
    this._getPreferences,
    this._savePreferences,
    this._toggleFavorite,
    this._start,
    this._playTracks,
    this._pause,
    this._resume,
    this._standBy,
    this._stop,
    this._skipTo,
    this._seek,
    this._setSpeed,
    this._watch,
  ) : super(const ListenIdle(ListenPreferences.defaults)) {
    _playback = _watch.playback().listen(_onPlayback, onError: _onPlayerError);
    _commands = _watch.commands().listen(_onCommand);
    _takeovers = _watch.takenOver().listen((_) => _onTakenOver());
  }

  /// Reads the listener's preferences; safe to call more than once.
  Future<void> init() => _preferencesLoad ??= _loadPreferences();

  Future<void> _loadPreferences() async {
    final result = await _getPreferences();
    if (isClosed) return;
    if (result case ApiSuccess(:final data)) {
      emit(state.withPreferences(data));
    }
  }

  /// Plays [surah] as [reciter] recites it, then the rest of [queue] (the
  /// whole Quran from [surah] when null), from [fromAyah] when played ayah
  /// by ayah.
  ///
  /// A [mode] different from the listener's is saved as their choice: the
  /// reader asks for ayah by ayah to start at an ayah.
  Future<void> playSurah(
    int surah, {
    required HubReciter reciter,
    List<int>? queue,
    int? fromAyah,
    ListenMode? mode,
  }) async {
    await init();
    if (mode != null && mode != state.preferences.mode) {
      await _change(state.preferences.copyWith(mode: mode));
    }
    _ordered = queue ?? [for (var s = 1; s <= 114; s++) s];
    final ordered = ListenQueue.of(
      _ordered,
      start: surah,
      shuffle: state.preferences.shuffle,
    );
    await _begin(ordered, reciter, fromAyah: fromAyah);
  }

  Future<void> togglePlayPause() async {
    switch (state) {
      case final ListenActive active when active.isCompleted:
        await _begin(active.queue, active.reciter);
      case final ListenActive active when active.isPlaying:
        await pause();
      case ListenActive():
        await resume();
      case final ListenFailure failure:
        await playSurah(
          failure.surahNumber,
          reciter: failure.reciter,
          queue: _ordered.isEmpty ? null : _ordered,
        );
      case ListenIdle() || ListenPreparing():
        break;
    }
  }

  Future<void> pause() async {
    if (state is! ListenActive) return;
    await _pause();
  }

  Future<void> resume() async {
    if (state is! ListenActive) return;
    await _resume();
  }

  Future<void> next() async {
    final current = state;
    if (current is! ListenActive) return;
    final next = current.queue.next(current.preferences.repeat);
    if (next != null) await _begin(next, current.reciter);
  }

  /// Back to the start of the surah, or to the one before when already
  /// near its start.
  Future<void> previous() async {
    final current = state;
    if (current is! ListenActive) return;
    final at = progress;
    if (at != null && at.position > restartThreshold) {
      await _seek(at.url, Duration.zero);
      return;
    }
    final previous = current.queue.previous(current.preferences.repeat);
    if (previous != null) await _begin(previous, current.reciter);
  }

  /// Plays [surah] from the queue being played.
  Future<void> jumpTo(int surah) async {
    final current = state;
    if (current is! ListenActive) return;
    final target = current.queue.jumpTo(surah);
    if (target != null) await _begin(target, current.reciter);
  }

  /// Plays [track] alone — one reciter's recitation of one ayah, to compare
  /// reciters — and stops after it.
  Future<void> preview(ListenTrack track) async {
    await init();
    final start = ++_starts;
    final preferences = state.preferences;
    _ordered = [track.surahNumber];
    final queue = ListenQueue.of(_ordered, start: track.surahNumber);
    emit(
      ListenPreparing(
        preferences,
        surahNumber: track.surahNumber,
        reciter: track.reciter,
      ),
    );
    final result = await _playTracks(
      [track],
      startIndex: 0,
      loopEach: false,
      speed: preferences.speed,
    );
    if (isClosed || start != _starts) return;
    _previewing = result is ApiSuccess;
    emit(switch (result) {
      ApiSuccess() => ListenActive(
        preferences,
        queue: queue,
        tracks: [track],
        trackIndex: 0,
        status: ListenStatus.loading,
      ),
      ApiFailure(:final failure) => ListenFailure(
        preferences,
        message: _messageOf(failure),
        surahNumber: track.surahNumber,
        reciter: track.reciter,
      ),
    });
  }

  /// Jumps to ayah [index] of the surah played ayah by ayah.
  Future<void> playTrack(int index) async {
    final current = state;
    if (current is! ListenActive ||
        index < 0 ||
        index >= current.tracks.length) {
      return;
    }
    await _skipTo(index);
  }

  /// The file on the player's position, while it is the current track's.
  ListenProgress? get progress {
    final current = state;
    final at = _watch.progress;
    if (current is! ListenActive || at == null) return null;
    return at.url == current.currentTrack.url ? at : null;
  }

  /// Whether the seek reached the player.
  Future<bool> seek(String url, Duration position) async =>
      await _seek(url, position) is ApiSuccess;

  Future<void> stop() async {
    _starts++;
    await _stop();
    if (!isClosed) emit(ListenIdle(state.preferences));
  }

  /// Saves [reciter] as the listener's choice, and replays the surah on
  /// with them when one plays.
  Future<bool> selectReciter(HubReciter reciter) async {
    final saved = await _change(
      state.preferences.copyWith(reciterId: reciter.id),
    );
    final current = state;
    if (current is ListenActive && current.reciter != reciter) {
      await _begin(
        current.queue,
        reciter,
        fromAyah: reciter.supportsAyahAudio ? current.currentTrack.ayah : null,
      );
    }
    return saved;
  }

  /// Switches between whole-surah files and ayah by ayah, carrying on from
  /// the ayah being played.
  Future<bool> setMode(ListenMode mode) async {
    if (mode == state.preferences.mode) return true;
    final saved = await _change(state.preferences.copyWith(mode: mode));
    final current = state;
    if (current is ListenActive) {
      await _begin(
        current.queue,
        current.reciter,
        fromAyah:
            mode == ListenMode.ayahByAyah ? current.currentTrack.ayah : null,
      );
    }
    return saved;
  }

  /// off → all → one → off.
  Future<bool> cycleRepeat() => _change(
    state.preferences.copyWith(
      repeat: switch (state.preferences.repeat) {
        ListenRepeat.off => ListenRepeat.all,
        ListenRepeat.all => ListenRepeat.one,
        ListenRepeat.one => ListenRepeat.off,
      },
    ),
  );

  Future<bool> cycleSpeed() async {
    final speed = state.preferences.speed.next;
    final saved = await _change(state.preferences.copyWith(speed: speed));
    if (state is ListenActive) await _setSpeed(speed);
    return saved;
  }

  Future<bool> toggleShuffle() async {
    final shuffle = !state.preferences.shuffle;
    final saved = await _change(state.preferences.copyWith(shuffle: shuffle));
    final current = state;
    if (current is ListenActive && _ordered.isNotEmpty) {
      emit(
        current.copyWith(queue: current.queue.reshuffled(shuffle, _ordered)),
      );
    }
    return saved;
  }

  Future<bool> toggleFavorite(int surah) async {
    await init();
    final result = await _toggleFavorite(state.preferences, surah);
    if (isClosed) return false;
    return switch (result) {
      ApiSuccess(:final data) => () {
        emit(state.withPreferences(data));
        return true;
      }(),
      ApiFailure() => false,
    };
  }

  /// When the sleep timer will pause the player; null while none is set.
  DateTime? get sleepEndsAt => _sleepEndsAt;

  /// Pauses the player after [after]; null cancels the timer. It runs on
  /// once the player screen is closed.
  void setSleepTimer(Duration? after) {
    _sleepTimer?.cancel();
    _sleepTimer = null;
    _sleepEndsAt = null;
    if (after != null && after > Duration.zero) {
      _sleepEndsAt = DateTime.now().add(after);
      _sleepTimer = Timer(after, () {
        _sleepTimer = null;
        _sleepEndsAt = null;
        unawaited(pause());
        if (!isClosed) emit(state.withPreferences(state.preferences));
      });
    }
    // A new state, so the timer's display redraws.
    emit(state.withPreferences(state.preferences));
  }

  // ── internals ──────────────────────────────────────────────────────────

  Future<void> _begin(
    ListenQueue queue,
    HubReciter reciter, {
    int? fromAyah,
  }) async {
    final start = ++_starts;
    _previewing = false;
    final wasActive = state is ListenActive;
    final preferences = state.preferences;
    emit(
      ListenPreparing(
        preferences,
        surahNumber: queue.current,
        reciter: reciter,
      ),
    );
    // Keeps the controls outside the app up while the next surah loads.
    if (wasActive) await _standBy();
    final result = await _start(
      queue.current,
      reciter: reciter,
      mode: preferences.mode,
      speed: preferences.speed,
      loopEach: false,
      fromAyah: fromAyah,
      isCurrent: () => !isClosed && start == _starts,
    );
    if (isClosed || start != _starts) return;
    switch (result) {
      case ApiSuccess(:final data):
        final updated = preferences.copyWith(
          last: ListenHistory(
            surahNumber: queue.current,
            reciterId: reciter.id,
          ),
        );
        emit(
          ListenActive(
            updated,
            queue: queue,
            tracks: data.tracks,
            trackIndex: data.startIndex,
            status: ListenStatus.loading,
          ),
        );
        unawaited(_savePreferences(updated));
      case ApiFailure(:final failure):
        emit(
          ListenFailure(
            preferences,
            message: _messageOf(failure),
            surahNumber: queue.current,
            reciter: reciter,
          ),
        );
    }
  }

  void _onPlayback(ListenPlayback playback) {
    final current = state;
    if (current is! ListenActive) return;
    if (playback.status == ListenStatus.completed) {
      unawaited(_onCompleted(current));
      return;
    }
    final entry = playback.entry;
    emit(
      current.copyWith(
        status:
            playback.status == ListenStatus.idle
                ? ListenStatus.loading
                : playback.status,
        trackIndex:
            entry != null && entry >= 0 && entry < current.tracks.length
                ? entry
                : current.trackIndex,
      ),
    );
  }

  Future<void> _onCompleted(ListenActive finished) async {
    final next =
        _previewing
            ? null
            : finished.queue.afterCompletion(finished.preferences.repeat);
    if (next == null) {
      emit(finished.copyWith(status: ListenStatus.completed));
      return;
    }
    await _begin(next, finished.reciter);
  }

  void _onCommand(ListenCommand command) {
    switch (command) {
      case ListenCommand.play:
        unawaited(resume());
      case ListenCommand.pause:
        unawaited(pause());
      case ListenCommand.next:
        unawaited(next());
      case ListenCommand.previous:
        unawaited(previous());
      case ListenCommand.stop:
        unawaited(stop());
    }
  }

  /// The mushaf's recitation or the azkar took the player.
  void _onTakenOver() {
    _starts++;
    if (!isClosed && state is! ListenIdle) emit(ListenIdle(state.preferences));
  }

  void _onPlayerError(Object error) {
    final current = state;
    if (isClosed || current is! ListenActive) return;
    _starts++;
    emit(
      ListenFailure(
        current.preferences,
        message: error is Failure ? error.message : FailureMessages.audio,
        surahNumber: current.surahNumber,
        reciter: current.reciter,
      ),
    );
  }

  Future<bool> _change(ListenPreferences preferences) async {
    emit(state.withPreferences(preferences));
    return await _savePreferences(preferences) is ApiSuccess;
  }

  static String _messageOf(Failure failure) => switch (failure) {
    NetworkFailure() => failure.message,
    ServerFailure(statusCode: 404) => FailureMessages.audioUnavailable,
    _ => FailureMessages.audio,
  };

  @override
  Future<void> close() async {
    _sleepTimer?.cancel();
    await _playback?.cancel();
    await _commands?.cancel();
    await _takeovers?.cancel();
    return super.close();
  }
}
