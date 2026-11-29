import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../../../domain/entities/calendar_range.dart';
import '../../../domain/entities/moon.dart';
import '../../../domain/usecases/get_moon_use_case.dart';
import '../../../domain/usecases/get_upcoming_new_moons_use_case.dart';
import '../calendar_section.dart';

part 'moon_phases_state.dart';

/// The moon on any day the calendar covers, and the next twelve new moons.
class MoonPhasesCubit extends Cubit<MoonPhasesState> {
  final GetMoonUseCase _getMoon;
  final GetUpcomingNewMoonsUseCase _getNewMoons;

  /// Counts the loads of each part, so only the latest one is shown.
  int _moonLoads = 0;
  int _newMoonLoads = 0;

  MoonPhasesCubit(this._getMoon, this._getNewMoons, {DateTime Function()? now})
    : super(
        MoonPhasesState(
          today: IslamicCalendarRange.calendarDay((now ?? DateTime.now)()),
        ),
      );

  Future<void> load() async {
    await Future.wait([loadMoon(), loadNewMoons()]);
  }

  /// Shows the moon on [date] (held to the days the calendar covers), or
  /// right now when null.
  Future<void> selectDate(DateTime? date) async {
    emit(
      state.copyWith(
        selectedDate:
            () =>
                date == null ? null : IslamicCalendarRange.clampGregorian(date),
      ),
    );
    await loadMoon();
  }

  Future<void> loadMoon() async {
    final load = ++_moonLoads;
    emit(state.copyWith(moon: const SectionLoading()));
    final result = await _getMoon(date: state.selectedDate);
    if (isClosed || load != _moonLoads) return;
    emit(
      state.copyWith(
        moon: switch (result) {
          ApiSuccess(:final data) => SectionLoaded(data),
          ApiFailure(:final failure) => SectionFailure(failure.message),
        },
      ),
    );
  }

  Future<void> loadNewMoons() async {
    final load = ++_newMoonLoads;
    if (state.newMoons is! SectionLoaded) {
      emit(state.copyWith(newMoons: const SectionLoading()));
    }
    final result = await _getNewMoons();
    if (isClosed || load != _newMoonLoads) return;
    emit(
      state.copyWith(
        newMoons: switch (result) {
          ApiSuccess(:final data) => SectionLoaded(data),
          ApiFailure(:final failure) =>
            state.newMoons is SectionLoaded<List<NewMoon>>
                ? state.newMoons
                : SectionFailure(failure.message),
        },
      ),
    );
  }
}
