import 'dart:async';

import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/quran_wird/domain/entities/wird_day.dart';
import 'package:mishkat_almasabih/features/quran_wird/domain/entities/wird_goals.dart';
import 'package:mishkat_almasabih/features/quran_wird/domain/repos/quran_listening_activity_repo.dart';
import 'package:mishkat_almasabih/features/quran_wird/domain/repos/wird_progress_repo.dart';

/// A wird kept in memory.
class FakeWirdProgressRepo implements WirdProgressRepo {
  WirdGoals goals;
  final Map<String, WirdDay> days;

  /// Makes every call fail while set.
  Failure? failWith;

  final _changes = StreamController<void>.broadcast();

  FakeWirdProgressRepo({
    this.goals = WirdGoals.defaults,
    Iterable<WirdDay> days = const [],
  }) : days = {for (final day in days) WirdDay.keyOf(day.date): day};

  @override
  Stream<void> get changes => _changes.stream;

  @override
  Future<ApiResult<WirdGoals>> getGoals() async =>
      failWith != null ? ApiResult.failure(failWith!) : ApiResult.success(goals);

  @override
  Future<ApiResult<void>> saveGoals(WirdGoals goals) async {
    if (failWith != null) return ApiResult.failure(failWith!);
    this.goals = goals;
    return const ApiResult.success(null);
  }

  @override
  Future<ApiResult<List<WirdDay>>> getDays() async =>
      failWith != null
          ? ApiResult.failure(failWith!)
          : ApiResult.success(days.values.toList());

  @override
  Future<ApiResult<void>> updateDay(
    DateTime date,
    WirdDay Function(WirdDay current) change,
  ) async {
    if (failWith != null) return ApiResult.failure(failWith!);
    final day = WirdDay.dateOnly(date);
    final key = WirdDay.keyOf(day);
    days[key] = change(days[key] ?? WirdDay.empty(day));
    _changes.add(null);
    return const ApiResult.success(null);
  }
}

class FakeListeningActivityRepo implements QuranListeningActivityRepo {
  final controller = StreamController<bool>.broadcast();

  @override
  Stream<bool> get isListening => controller.stream;
}
