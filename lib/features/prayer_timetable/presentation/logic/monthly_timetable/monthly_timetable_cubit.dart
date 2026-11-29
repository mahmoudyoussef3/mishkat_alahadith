import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/entities/monthly_timetable.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/usecases/get_monthly_timetable_use_case.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/usecases/get_timetable_context_use_case.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/logic/prayer_timetable_messages.dart';

part 'monthly_timetable_state.dart';

/// A month's timetable, starting with the current month, stepping a month
/// at a time.
class MonthlyTimetableCubit extends Cubit<MonthlyTimetableState> {
  final GetTimetableContextUseCase _getContext;
  final GetMonthlyTimetableUseCase _getMonth;
  final DateTime Function() _clock;

  /// Counts loads, so only the latest one is shown.
  int _loads = 0;

  MonthlyTimetableCubit(
    this._getContext,
    this._getMonth, {
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now,
       super(_loadingAt((clock ?? DateTime.now)()));

  static MonthlyTimetableLoading _loadingAt(DateTime now) =>
      MonthlyTimetableLoading(year: now.year, month: now.month);

  /// Loads the month the cubit is on (the current one at first).
  Future<void> load() => _show(state.year, state.month);

  Future<void> showNextMonth() => _show(state.year, state.month + 1);

  Future<void> showPreviousMonth() => _show(state.year, state.month - 1);

  Future<void> showCurrentMonth() {
    final now = _clock();
    return _show(now.year, now.month);
  }

  bool get isOnCurrentMonth {
    final now = _clock();
    return state.year == now.year && state.month == now.month;
  }

  Future<void> _show(int year, int month) async {
    final first = DateTime(year, month);
    final load = ++_loads;
    emit(MonthlyTimetableLoading(year: first.year, month: first.month));

    final context = await _getContext();
    if (isClosed || load != _loads) return;
    final result = switch (context) {
      ApiSuccess(:final data) => await _getMonth(
        data,
        year: first.year,
        month: first.month,
      ),
      ApiFailure(:final failure) => ApiResult<MonthlyTimetable>.failure(
        failure,
      ),
    };
    if (isClosed || load != _loads) return;
    emit(switch (result) {
      ApiSuccess(:final data) => MonthlyTimetableLoaded(
        timetable: data,
        todayIndex: data.indexOf(_clock()),
      ),
      ApiFailure(:final failure) => MonthlyTimetableFailure(
        PrayerTimetableMessages.timetable(failure),
        year: first.year,
        month: first.month,
      ),
    });
  }
}
