import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/entities/daily_prayer_times.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/entities/prayer_slot.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/entities/prayer_status.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/entities/timetable_context.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/usecases/get_daily_prayer_times_use_case.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/usecases/get_prayer_status_use_case.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/usecases/get_timetable_context_use_case.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/logic/prayer_timetable_messages.dart';

part 'prayer_timetable_home_state.dart';

/// Today's server timetable with the next prayer counted down every second.
///
/// At midnight (on the device) the next day is loaded; after isha,
/// tomorrow's times are fetched once so the countdown to fajr is exact.
class PrayerTimetableHomeCubit extends Cubit<PrayerTimetableHomeState> {
  final GetTimetableContextUseCase _getContext;
  final GetDailyPrayerTimesUseCase _getDay;
  final GetPrayerStatusUseCase _getStatus;
  final DateTime Function() _clock;
  final Stream<void> Function() _ticker;

  StreamSubscription<void>? _ticks;

  /// Counts loads, so only the latest one is shown.
  int _loads = 0;
  bool _loading = false;

  /// The day whose next day's times were asked for, so a failed fetch is
  /// not retried every second.
  DateTime? _tomorrowAskedFor;

  /// [clock] and [ticker] are for tests; the ticker defaults to once a
  /// second.
  PrayerTimetableHomeCubit(
    this._getContext,
    this._getDay,
    this._getStatus, {
    DateTime Function()? clock,
    Stream<void> Function()? ticker,
  }) : _clock = clock ?? DateTime.now,
       _ticker = ticker ?? _everySecond,
       super(const PrayerTimetableHomeLoading());

  static Stream<void> _everySecond() =>
      Stream<void>.periodic(const Duration(seconds: 1));

  /// Loads today's timetable. When [silent], the one shown stays on screen
  /// until the new one arrives, and stays if it cannot be had.
  Future<void> load({bool silent = false}) async {
    final load = ++_loads;
    _loading = true;
    final keepShown = silent && state is PrayerTimetableHomeLoaded;
    if (!keepShown) emit(const PrayerTimetableHomeLoading());

    final next = await _loadToday();
    if (isClosed || load != _loads) return;
    _loading = false;
    if (next is PrayerTimetableHomeFailure && keepShown) return;
    emit(next);
    if (next is PrayerTimetableHomeLoaded) _startTicking();
  }

  /// Reloads when the location or the settings changed since the shown
  /// timetable was loaded — on coming back from a screen that changes them.
  Future<void> reloadIfContextChanged() async {
    final shown = state;
    if (shown is PrayerTimetableHomeLoading) return;
    if (shown is PrayerTimetableHomeFailure) return load();
    final result = await _getContext();
    if (isClosed) return;
    if (result case ApiSuccess(:final data)
        when shown is PrayerTimetableHomeLoaded && data != shown.context) {
      await load(silent: true);
    }
  }

  Future<PrayerTimetableHomeState> _loadToday() async {
    final TimetableContext context;
    switch (await _getContext()) {
      case ApiFailure(:final failure):
        return PrayerTimetableHomeFailure(
          PrayerTimetableMessages.timetable(failure),
        );
      case ApiSuccess(:final data):
        context = data;
    }

    final now = _clock();
    final date = DateTime(now.year, now.month, now.day);
    final DailyPrayerTimes today;
    switch (await _getDay(context, date)) {
      case ApiFailure(:final failure):
        return PrayerTimetableHomeFailure(
          PrayerTimetableMessages.timetable(failure),
        );
      case ApiSuccess(:final data):
        today = data;
    }

    var status = _getStatus(today, _clock());
    DailyPrayerTimes? tomorrow;
    if (status.nextIsTomorrow) {
      tomorrow = await _tomorrowOf(context, date);
      status = _getStatus(today, _clock(), tomorrow: tomorrow);
    }
    return PrayerTimetableHomeLoaded(
      context: context,
      date: date,
      today: today,
      tomorrow: tomorrow,
      status: status,
    );
  }

  Future<DailyPrayerTimes?> _tomorrowOf(
    TimetableContext context,
    DateTime date,
  ) async {
    _tomorrowAskedFor = date;
    final next = DateTime(date.year, date.month, date.day + 1);
    return switch (await _getDay(context, next)) {
      ApiSuccess(:final data) => data,
      ApiFailure() => null,
    };
  }

  void _startTicking() {
    _ticks ??= _ticker().listen((_) => _tick());
  }

  void _tick() {
    final shown = state;
    if (shown is! PrayerTimetableHomeLoaded || _loading) return;
    final now = _clock();
    if (now.year != shown.date.year ||
        now.month != shown.date.month ||
        now.day != shown.date.day) {
      load(silent: true);
      return;
    }
    final status = _getStatus(shown.today, now, tomorrow: shown.tomorrow);
    if (status.nextIsTomorrow &&
        shown.tomorrow == null &&
        _tomorrowAskedFor != shown.date) {
      _fetchTomorrow(shown);
    }
    if (status != shown.status) emit(shown.withStatus(status));
  }

  Future<void> _fetchTomorrow(PrayerTimetableHomeLoaded shown) async {
    final load = _loads;
    final tomorrow = await _tomorrowOf(shown.context, shown.date);
    final current = state;
    if (isClosed ||
        load != _loads ||
        tomorrow == null ||
        current is! PrayerTimetableHomeLoaded) {
      return;
    }
    emit(
      current.withTomorrow(
        tomorrow,
        _getStatus(current.today, _clock(), tomorrow: tomorrow),
      ),
    );
  }

  @override
  Future<void> close() async {
    await _ticks?.cancel();
    return super.close();
  }
}
