import 'dart:async';
import 'dart:developer' as developer;

import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/quran_wird/domain/usecases/wird_progress_use_cases.dart';

import '../entities/quran_now_playing.dart';
import '../repos/dashboard_widget_repo.dart';

/// Keeps what only the "مشكاة اليوم" widget shows true while the app runs:
/// the wird after each change to it, and the recitation as it plays, pauses
/// and stops. The widget itself moves the wird on to a new day while the
/// app is closed.
class DashboardWidgetSync {
  final DashboardWidgetRepo _repo;
  final GetWirdInsightsUseCase _getInsights;
  final WatchWirdChangesUseCase _watchWirdChanges;

  final _subscriptions = <StreamSubscription<void>>[];
  var _started = false;

  /// Counts wird loads, so only the latest one is shown.
  var _wirdLoads = 0;

  DashboardWidgetSync(this._repo, this._getInsights, this._watchWirdChanges);

  /// Starts keeping the widget in step; safe to call more than once.
  Future<void> start() async {
    if (_started) return;
    _started = true;
    _subscriptions
      ..add(_watchWirdChanges().listen((_) => unawaited(_showWird())))
      ..add(
        _repo.watchQuranNowPlaying().listen(
          (nowPlaying) => unawaited(_showNowPlaying(nowPlaying)),
          onError:
              (Object error, StackTrace stackTrace) => developer.log(
                'Now playing failed',
                name: 'DashboardWidgetSync',
                error: error,
                stackTrace: stackTrace,
              ),
        ),
      );
    await _showWird();
  }

  Future<void> stop() async {
    _started = false;
    final subscriptions = [..._subscriptions];
    _subscriptions.clear();
    for (final subscription in subscriptions) {
      await subscription.cancel();
    }
  }

  /// A wird that cannot be read leaves the widget showing the last one.
  Future<void> _showWird() async {
    final load = ++_wirdLoads;
    final insights = await _getInsights();
    // A newer change is on its way, with a newer wird.
    if (load != _wirdLoads || !_started) return;
    switch (insights) {
      case ApiSuccess(:final data):
        _logFailure('show the wird', await _repo.showWird(data));
      case ApiFailure(:final failure):
        developer.log(
          'Could not read the wird: $failure',
          name: 'DashboardWidgetSync',
        );
    }
  }

  Future<void> _showNowPlaying(QuranNowPlaying? nowPlaying) async {
    _logFailure(
      'show the recitation',
      await _repo.showNowPlaying(nowPlaying),
    );
  }

  static void _logFailure(String what, ApiResult<void> result) {
    if (result case ApiFailure(:final failure)) {
      developer.log('Could not $what: $failure', name: 'DashboardWidgetSync');
    }
  }
}
