import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/entities/ramadan_timetable.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/entities/timetable_context.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/usecases/get_ramadan_timetable_use_case.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/usecases/get_timetable_context_use_case.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/usecases/get_upcoming_ramadan_use_case.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/logic/prayer_timetable_messages.dart';

part 'ramadan_timetable_state.dart';

/// The Ramadan timetable: the current or next Ramadan at first, then any
/// Gregorian year the server covers.
class RamadanTimetableCubit extends Cubit<RamadanTimetableState> {
  static const int firstYear = GetRamadanTimetableUseCase.firstYear;
  static const int lastYear = GetRamadanTimetableUseCase.lastYear;

  final GetTimetableContextUseCase _getContext;
  final GetUpcomingRamadanUseCase _getUpcoming;
  final GetRamadanTimetableUseCase _getRamadan;
  final DateTime Function() _clock;

  /// Counts loads, so only the latest one is shown.
  int _loads = 0;

  /// Set once the user picks a year or a Ramadan; until then [reload]
  /// looks for the current or next one again.
  ({int year, int? hijriYear})? _chosen;

  RamadanTimetableCubit(
    this._getContext,
    this._getUpcoming,
    this._getRamadan, {
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now,
       super(RamadanTimetableLoading(year: (clock ?? DateTime.now)().year));

  /// The current Ramadan, or the next one.
  Future<void> load() {
    _chosen = null;
    return _run(
      state.year,
      (context, today) => _getUpcoming(context, today),
    );
  }

  /// The (first) Ramadan beginning in [year], within the server's range.
  Future<void> showYear(int year) async {
    if (!GetRamadanTimetableUseCase.isSupportedYear(year)) return;
    _chosen = (year: year, hijriYear: null);
    await _run(year, (context, _) => _getRamadan(context, year: year));
  }

  /// One of the two Ramadans of the year shown.
  Future<void> showHijriYear(int hijriYear) async {
    final year = state.year;
    _chosen = (year: year, hijriYear: hijriYear);
    await _run(
      year,
      (context, _) => _getRamadan(context, year: year, hijriYear: hijriYear),
    );
  }

  /// Loads again what is shown — after the settings change, say.
  Future<void> reload() async {
    final chosen = _chosen;
    if (chosen == null) return load();
    await _run(
      chosen.year,
      (context, _) => _getRamadan(
        context,
        year: chosen.year,
        hijriYear: chosen.hijriYear,
      ),
    );
  }

  Future<void> _run(
    int year,
    Future<ApiResult<RamadanTimetable>> Function(
      TimetableContext context,
      DateTime today,
    )
    request,
  ) async {
    final load = ++_loads;
    emit(RamadanTimetableLoading(year: year));
    final now = _clock();
    final today = DateTime(now.year, now.month, now.day);
    final context = await _getContext();
    if (isClosed || load != _loads) return;
    final result = switch (context) {
      ApiSuccess(:final data) => await request(data, today),
      ApiFailure(:final failure) => ApiResult<RamadanTimetable>.failure(
        failure,
      ),
    };
    if (isClosed || load != _loads) return;
    emit(switch (result) {
      ApiSuccess(:final data) => RamadanTimetableLoaded(
        timetable: data,
        today: today,
      ),
      ApiFailure(:final failure) => RamadanTimetableFailure(
        PrayerTimetableMessages.ramadan(failure),
        year: year,
      ),
    });
  }
}
