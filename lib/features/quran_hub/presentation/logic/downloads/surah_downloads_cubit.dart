import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../../../domain/entities/surah_download.dart';
import '../../../domain/usecases/surah_download_use_cases.dart';

part 'surah_downloads_state.dart';

/// Surah recitations saved on the device to listen to offline.
///
/// App-wide, so a download goes on while the listener moves between
/// screens, and every screen shows where it stands.
class SurahDownloadsCubit extends Cubit<SurahDownloads> {
  final GetDownloadedSurahsUseCase _getDownloads;
  final DownloadSurahUseCase _download;
  final CancelSurahDownloadUseCase _cancel;
  final DeleteSurahDownloadUseCase _delete;

  /// Each download under way, by the attempt that started it: a cancelled
  /// attempt is no longer here, so whatever it still reports is ignored,
  /// even once the surah is downloaded again.
  final Map<SurahDownloadKey, Object> _attempts = {};

  /// Bumped as downloads are saved or removed, so a read of the device
  /// that overlaps one is read again.
  int _changes = 0;

  SurahDownloadsCubit(
    this._getDownloads,
    this._download,
    this._cancel,
    this._delete,
  ) : super(const SurahDownloads());

  /// Reads what is on the device. A read that fails shows nothing saved;
  /// the surahs still play from the device, which is checked again then.
  Future<void> load() async {
    // Three reads at most: a fourth change during them is not worth
    // chasing, and its own update stands.
    for (var read = 0; read < 3; read++) {
      final changes = _changes;
      final result = await _getDownloads();
      if (isClosed) return;
      if (changes != _changes) continue;
      if (result case ApiSuccess(:final data)) {
        emit(state.copyWith(saved: {for (final d in data) d.key: d}));
      }
      return;
    }
  }

  /// Saves [surah] by [reciterId] on the device. The message to show when
  /// it fails; null once saved, when cancelled, or when already saved or
  /// under way.
  Future<String?> download(int surah, int reciterId) async {
    final key = (surah: surah, reciterId: reciterId);
    if (state.saved.containsKey(key) || _attempts.containsKey(key)) {
      return null;
    }
    final attempt = _attempts[key] = Object();
    bool current() => !isClosed && identical(_attempts[key], attempt);
    emit(state.copyWith(running: {...state.running, key: null}));
    final result = await _download(
      surah,
      reciterId,
      onProgress: (fraction) {
        if (current()) _onProgress(key, fraction);
      },
      isCancelled: () => !current(),
    );
    if (isClosed) return null;
    if (!current()) {
      // Cancelled; one that finished before it could be stopped is on the
      // device all the same.
      if (result case ApiSuccess(:final data)) _saved(data);
      return null;
    }
    _attempts.remove(key);
    final running = {...state.running}..remove(key);
    switch (result) {
      case ApiSuccess(:final data):
        _changes++;
        emit(
          SurahDownloads(saved: {...state.saved, key: data}, running: running),
        );
        return null;
      case ApiFailure(:final failure):
        emit(state.copyWith(running: running));
        return _messageOf(failure);
    }
  }

  void cancel(int surah, int reciterId) {
    final key = (surah: surah, reciterId: reciterId);
    if (_attempts.remove(key) == null) return;
    emit(state.copyWith(running: {...state.running}..remove(key)));
    // Nothing to show: a download that cannot be stopped ends by itself.
    _cancel(surah, reciterId);
  }

  /// Whether [surah] by [reciterId] was removed from the device.
  Future<bool> delete(int surah, int reciterId) async {
    final result = await _delete(surah, reciterId);
    if (isClosed) return false;
    final key = (surah: surah, reciterId: reciterId);
    return switch (result) {
      ApiSuccess() => () {
        _changes++;
        emit(state.copyWith(saved: {...state.saved}..remove(key)));
        return true;
      }(),
      ApiFailure() => false,
    };
  }

  void _saved(DownloadedSurah download) {
    _changes++;
    emit(state.copyWith(saved: {...state.saved, download.key: download}));
  }

  /// Shows each whole percent reached, not each chunk that arrives, so the
  /// screens redraw a hundred times at most.
  void _onProgress(SurahDownloadKey key, double? fraction) {
    if (isClosed || !state.running.containsKey(key)) return;
    final previous = state.running[key];
    final shown = fraction?.clamp(0.0, 1.0);
    if (shown == null
        ? previous == null
        : previous != null &&
            (shown * 100).floor() == (previous * 100).floor()) {
      return;
    }
    emit(state.copyWith(running: {...state.running, key: shown}));
  }

  static String _messageOf(Failure failure) => switch (failure) {
    NetworkFailure() || UnexpectedFailure() => failure.message,
    ServerFailure(statusCode: 404) => FailureMessages.audioUnavailable,
    _ => FailureMessages.audioDownload,
  };
}
