import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/quran/domain/entities/quran_metrics.dart';

import '../entities/wird_goals.dart';
import '../entities/wird_insights.dart';
import '../repos/quran_listening_activity_repo.dart';
import '../repos/wird_progress_repo.dart';
import '../services/wird_insights_calculator.dart';

class GetWirdGoalsUseCase {
  final WirdProgressRepo _repo;

  GetWirdGoalsUseCase(this._repo);

  Future<ApiResult<WirdGoals>> call() => _repo.getGoals();
}

/// Saves new goals, and holds today to them: lowering a goal on a day it
/// was too ambitious should let the day count.
class SaveWirdGoalsUseCase {
  final WirdProgressRepo _repo;
  final DateTime Function() _now;

  SaveWirdGoalsUseCase(this._repo, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  Future<ApiResult<void>> call(WirdGoals goals) async {
    final clamped = WirdGoals.clamped(
      listeningMinutes: goals.listeningMinutes,
      readingPages: goals.readingPages,
    );
    final saved = await _repo.saveGoals(clamped);
    if (saved is ApiFailure) return saved;
    return _repo.updateDay(_now(), (day) => day.withGoals(clamped));
  }
}

class GetWirdInsightsUseCase {
  final WirdProgressRepo _repo;
  final DateTime Function() _now;

  GetWirdInsightsUseCase(this._repo, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  Future<ApiResult<WirdInsights>> call() async {
    final (goalsResult, daysResult) =
        await (_repo.getGoals(), _repo.getDays()).wait;
    return switch ((goalsResult, daysResult)) {
      (ApiFailure(:final failure), _) ||
      (_, ApiFailure(:final failure)) => ApiResult.failure(failure),
      (ApiSuccess(data: final goals), ApiSuccess(data: final days)) =>
        ApiResult.success(
          WirdInsightsCalculator.calculate(
            days: days,
            goals: goals,
            now: _now(),
          ),
        ),
    };
  }
}

/// Adds time spent listening to the Quran to today.
class RecordListeningUseCase {
  final WirdProgressRepo _repo;
  final DateTime Function() _now;

  RecordListeningUseCase(this._repo, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  Future<ApiResult<void>> call(int seconds) async {
    if (seconds <= 0) return const ApiResult.success(null);
    return switch (await _repo.getGoals()) {
      ApiFailure(:final failure) => ApiResult.failure(failure),
      ApiSuccess(data: final goals) => await _repo.updateDay(
        _now(),
        (day) => day.addListening(seconds, goals),
      ),
    };
  }
}

/// Adds a mushaf page the reader has read to today.
class RecordPageReadUseCase {
  final WirdProgressRepo _repo;
  final DateTime Function() _now;

  RecordPageReadUseCase(this._repo, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  Future<ApiResult<void>> call(int page) async {
    if (!QuranMetrics.isValidPage(page)) {
      return const ApiResult.failure(UnexpectedFailure());
    }
    return switch (await _repo.getGoals()) {
      ApiFailure(:final failure) => ApiResult.failure(failure),
      ApiSuccess(data: final goals) => await _repo.updateDay(
        _now(),
        (day) => day.addPage(page, goals),
      ),
    };
  }
}

/// Whether a recitation of the Quran is sounding.
class WatchQuranListeningUseCase {
  final QuranListeningActivityRepo _repo;

  WatchQuranListeningUseCase(this._repo);

  Stream<bool> call() => _repo.isListening;
}

/// An event after each change to the wird's record.
class WatchWirdChangesUseCase {
  final WirdProgressRepo _repo;

  WatchWirdChangesUseCase(this._repo);

  Stream<void> call() => _repo.changes;
}
