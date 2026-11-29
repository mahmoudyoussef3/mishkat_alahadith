import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../../../domain/entities/islamic_event.dart';
import '../../../domain/usecases/get_islamic_events_use_case.dart';

part 'islamic_events_state.dart';

/// Every yearly event, the next one placed in time.
class IslamicEventsCubit extends Cubit<IslamicEventsState> {
  final GetIslamicEventsUseCase _getEvents;

  /// Counts loads, so only the latest one is shown.
  int _loads = 0;

  IslamicEventsCubit(this._getEvents) : super(const IslamicEventsLoading());

  /// Loads the events; the list shown stays while it reloads.
  Future<void> load() async {
    final load = ++_loads;
    if (state is! IslamicEventsLoaded) emit(const IslamicEventsLoading());
    final result = await _getEvents();
    if (isClosed || load != _loads) return;
    switch (result) {
      case ApiSuccess(:final data):
        emit(IslamicEventsLoaded(data));
      case ApiFailure(:final failure):
        if (state is! IslamicEventsLoaded) {
          emit(IslamicEventsFailure(failure.message));
        }
    }
  }
}
