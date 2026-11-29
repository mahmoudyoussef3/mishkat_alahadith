import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../../../domain/entities/date_conversion.dart';
import '../../../domain/entities/islamic_event.dart';
import '../../../domain/entities/moon.dart';
import '../../../domain/usecases/get_islamic_events_use_case.dart';
import '../../../domain/usecases/get_moon_use_case.dart';
import '../../../domain/usecases/get_today_hijri_use_case.dart';
import '../calendar_section.dart';

part 'islamic_calendar_home_state.dart';

/// Today in both calendars, the moon right now and the next event, for the
/// calendar home. Each card loads, fails and retries on its own; a card
/// already shown stays while it reloads.
class IslamicCalendarHomeCubit extends Cubit<IslamicCalendarHomeState> {
  final GetTodayHijriUseCase _getToday;
  final GetMoonUseCase _getMoon;
  final GetIslamicEventsUseCase _getEvents;

  /// Counts the loads of each card, so only the latest one is shown.
  int _todayLoads = 0;
  int _moonLoads = 0;
  int _eventLoads = 0;

  IslamicCalendarHomeCubit(this._getToday, this._getMoon, this._getEvents)
    : super(const IslamicCalendarHomeState());

  /// Loads every card.
  Future<void> load() async {
    await Future.wait([loadToday(), loadMoon(), loadEvents()]);
  }

  Future<void> loadToday() async {
    final load = ++_todayLoads;
    if (state.today is! SectionLoaded) {
      emit(state.copyWith(today: const SectionLoading()));
    }
    final result = await _getToday();
    if (isClosed || load != _todayLoads) return;
    emit(state.copyWith(today: _section(result, state.today)));
  }

  Future<void> loadMoon() async {
    final load = ++_moonLoads;
    if (state.moon is! SectionLoaded) {
      emit(state.copyWith(moon: const SectionLoading()));
    }
    final result = await _getMoon();
    if (isClosed || load != _moonLoads) return;
    emit(state.copyWith(moon: _section(result, state.moon)));
  }

  Future<void> loadEvents() async {
    final load = ++_eventLoads;
    if (state.events is! SectionLoaded) {
      emit(state.copyWith(events: const SectionLoading()));
    }
    final result = await _getEvents();
    if (isClosed || load != _eventLoads) return;
    emit(state.copyWith(events: _section(result, state.events)));
  }

  /// [result] as a card's content; a failed reload keeps what was shown.
  static CalendarSection<T> _section<T>(
    ApiResult<T> result,
    CalendarSection<T> shown,
  ) => switch (result) {
    ApiSuccess(:final data) => SectionLoaded(data),
    ApiFailure(:final failure) =>
      shown is SectionLoaded<T> ? shown : SectionFailure(failure.message),
  };
}
