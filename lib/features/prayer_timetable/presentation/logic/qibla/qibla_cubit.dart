import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/entities/qibla_direction.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/entities/timetable_context.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/usecases/get_qibla_direction_use_case.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/usecases/get_timetable_context_use_case.dart';

part 'qibla_state.dart';

/// The bearing and distance to the Kaaba from the saved prayer location.
class QiblaCubit extends Cubit<QiblaState> {
  final GetTimetableContextUseCase _getContext;
  final GetQiblaDirectionUseCase _getQibla;

  /// Counts loads, so only the latest one is shown.
  int _loads = 0;

  QiblaCubit(this._getContext, this._getQibla) : super(const QiblaLoading());

  Future<void> load() async {
    final load = ++_loads;
    emit(const QiblaLoading());
    final context = await _getContext();
    if (isClosed || load != _loads) return;
    final TimetableLocation location;
    switch (context) {
      case ApiFailure(:final failure):
        emit(QiblaFailure(failure.message));
        return;
      case ApiSuccess(:final data):
        location = data.location;
    }
    final result = await _getQibla(location);
    if (isClosed || load != _loads) return;
    emit(switch (result) {
      ApiSuccess(:final data) => QiblaLoaded(direction: data, location: location),
      ApiFailure(:final failure) => QiblaFailure(failure.message),
    });
  }

  /// Reloads when the saved location changed since the bearing was loaded.
  Future<void> reloadIfLocationChanged() async {
    final shown = state;
    if (shown is QiblaLoading) return;
    if (shown is QiblaFailure) return load();
    final result = await _getContext();
    if (isClosed) return;
    if (result case ApiSuccess(:final data)
        when shown is QiblaLoaded && data.location != shown.location) {
      await load();
    }
  }
}
