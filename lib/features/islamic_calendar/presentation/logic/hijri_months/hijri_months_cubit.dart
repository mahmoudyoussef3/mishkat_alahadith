import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../../../domain/entities/calendar_range.dart';
import '../../../domain/entities/hijri_date.dart';
import '../../../domain/entities/hijri_months.dart';
import '../../../domain/usecases/get_hijri_year_overview_use_case.dart';
import '../../../domain/usecases/get_today_hijri_use_case.dart';

part 'hijri_months_state.dart';

/// The months of a Hijri year, opening on the current one, with a stepper
/// through 1356–1500.
class HijriMonthsCubit extends Cubit<HijriMonthsState> {
  final GetTodayHijriUseCase _getToday;
  final GetHijriYearOverviewUseCase _getOverview;

  /// Counts loads, so only the latest one is shown.
  int _loads = 0;

  HijriMonthsCubit(this._getToday, this._getOverview)
    : super(const HijriMonthsLoading());

  /// Finds today's Hijri year and shows it; without today, the service's
  /// current year.
  Future<void> load() async {
    final load = ++_loads;
    emit(HijriMonthsLoading(year: state.year, today: state.today));
    final today = switch (await _getToday()) {
      ApiSuccess(:final data) => data.hijri,
      ApiFailure() => null,
    };
    if (isClosed || load != _loads) return;
    await _show(today?.year, today: today, load: load);
  }

  Future<void> showYear(int year) async {
    if (!IslamicCalendarRange.coversHijriYear(year)) return;
    await _show(year, today: state.today, load: ++_loads);
  }

  Future<void> nextYear() async {
    final year = state.year;
    if (year != null && state.canGoForward) await showYear(year + 1);
  }

  Future<void> previousYear() async {
    final year = state.year;
    if (year != null && state.canGoBack) await showYear(year - 1);
  }

  /// Tries the year shown again, or the whole load when no year is known.
  Future<void> retry() async {
    final year = state.year;
    if (year == null) return load();
    await showYear(year);
  }

  Future<void> _show(
    int? year, {
    required HijriDate? today,
    required int load,
  }) async {
    emit(HijriMonthsLoading(year: year, today: today));
    final result = await _getOverview(year: year);
    if (isClosed || load != _loads) return;
    emit(switch (result) {
      ApiSuccess(:final data) => HijriMonthsLoaded(data, today: today),
      ApiFailure(:final failure) => HijriMonthsFailure(
        failure.message,
        year: year,
        today: today,
      ),
    });
  }
}
