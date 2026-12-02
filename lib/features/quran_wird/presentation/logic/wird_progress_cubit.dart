import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:mishkat_almasabih/core/networking/api_result.dart';

import 'package:mishkat_almasabih/features/quran/domain/usecases/get_last_read_use_case.dart';

import '../../domain/entities/wird_goals.dart';
import '../../domain/entities/wird_insights.dart';
import '../../domain/usecases/wird_progress_use_cases.dart';

part 'wird_progress_state.dart';

/// The daily wird: goals, progress and streaks, for the home card and the
/// insights screen.
///
/// App-wide, started once at launch: it counts the time a recitation of the
/// Quran plays, wherever the reader is in the app, and picks up the pages
/// the mushaf reports through the record they share.
class WirdProgressCubit extends Cubit<WirdProgressState> {
  /// How often the time listened to is written while a recitation plays.
  static const Duration flushInterval = Duration(seconds: 10);

  final GetWirdInsightsUseCase _getInsights;
  final GetLastReadUseCase _getLastRead;
  final SaveWirdGoalsUseCase _saveGoals;
  final RecordListeningUseCase _recordListening;
  final WatchQuranListeningUseCase _watchListening;
  final WatchWirdChangesUseCase _watchChanges;
  final DateTime Function() _now;

  StreamSubscription<bool>? _listening;
  StreamSubscription<void>? _changes;
  Timer? _flushTimer;

  /// Where the time not yet written started; null while nothing plays.
  DateTime? _listeningSince;

  /// Counts loads, so only the latest one's outcome is shown.
  int _loads = 0;
  bool _started = false;

  WirdProgressCubit(
    this._getInsights,
    this._getLastRead,
    this._saveGoals,
    this._recordListening,
    this._watchListening,
    this._watchChanges, {
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now,
       super(const WirdProgressLoading());

  /// Starts counting and loads the progress; safe to call more than once.
  Future<void> start() async {
    if (_started) return;
    _started = true;
    _changes = _watchChanges().listen((_) => unawaited(load()));
    _listening = _watchListening().listen(
      onListeningChanged,
      onError: (Object error, StackTrace stackTrace) => developer.log(
        'Listening activity failed',
        name: 'WirdProgressCubit',
        error: error,
        stackTrace: stackTrace,
      ),
    );
    await load();
  }

  /// Reads the progress again, e.g. after a day has passed.
  Future<void> load() async {
    final load = ++_loads;
    final (result, lastRead) = await (_getInsights(), _getLastRead()).wait;
    if (isClosed || load != _loads) return;
    switch (result) {
      case ApiSuccess(:final data):
        emit(
          WirdProgressLoaded(
            data,
            isListening: _listeningSince != null,
            // Where "continue reading" goes; the first page when nothing
            // was read yet, or it cannot be told.
            lastReadPage: switch (lastRead) {
              ApiSuccess(data: final last?) => last.page,
              _ => null,
            },
          ),
        );
      case ApiFailure(:final failure):
        // A reload that fails keeps what is shown; only a first load fails
        // the card.
        if (state is! WirdProgressLoaded) {
          emit(WirdProgressFailed(failure.message));
        }
    }
  }

  /// Keeps [goals] and counts today against them. Returns null on success,
  /// or a message fit to show when they could not be kept. The write
  /// announces itself, which reloads the progress.
  Future<String?> saveGoals(WirdGoals goals) async {
    final result = await _saveGoals(goals);
    if (result case ApiFailure(:final failure)) {
      developer.log(
        'Could not save the wird goals: $failure',
        name: 'WirdProgressCubit',
      );
      return failure.message;
    }
    return null;
  }

  @visibleForTesting
  void onListeningChanged(bool listening) {
    if (listening) {
      if (_listeningSince != null) return;
      _listeningSince = _now();
      _flushTimer = Timer.periodic(flushInterval, (_) => unawaited(flush()));
      final current = state;
      if (current is WirdProgressLoaded) emit(current.withListening(true));
    } else {
      _flushTimer?.cancel();
      _flushTimer = null;
      final wasListening = _listeningSince != null;
      unawaited(flush());
      _listeningSince = null;
      final current = state;
      if (wasListening && current is WirdProgressLoaded) {
        emit(current.withListening(false));
      }
    }
  }

  /// Writes the whole seconds listened to since the last write, keeping the
  /// remainder for the next one.
  @visibleForTesting
  Future<void> flush() async {
    final since = _listeningSince;
    if (since == null) return;
    final seconds = _now().difference(since).inSeconds;
    if (seconds <= 0) return;
    _listeningSince = since.add(Duration(seconds: seconds));
    final result = await _recordListening(seconds);
    if (result case ApiFailure(:final failure)) {
      developer.log(
        'Could not record $seconds s of listening: $failure',
        name: 'WirdProgressCubit',
      );
      // Not lost: the next write takes them too, while still listening.
      final current = _listeningSince;
      if (current != null) {
        _listeningSince = current.subtract(Duration(seconds: seconds));
      }
    }
  }

  @override
  Future<void> close() async {
    _flushTimer?.cancel();
    await _listening?.cancel();
    await _changes?.cancel();
    return super.close();
  }
}
