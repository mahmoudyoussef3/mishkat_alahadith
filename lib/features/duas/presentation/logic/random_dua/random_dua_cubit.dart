import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/duas/domain/entities/dua_detail.dart';
import 'package:mishkat_almasabih/features/duas/domain/usecases/get_random_dua_use_case.dart';

part 'random_dua_state.dart';

/// The dua of the moment on the duas home.
class RandomDuaCubit extends Cubit<RandomDuaState> {
  final GetRandomDuaUseCase _getRandom;

  /// Counts loads, so only the latest one is shown.
  int _loads = 0;

  RandomDuaCubit(this._getRandom) : super(const RandomDuaLoading());

  /// Picks another dua. The one shown stays while the next loads.
  Future<void> load() async {
    final load = ++_loads;
    emit(
      RandomDuaLoading(
        previous: switch (state) {
          RandomDuaLoaded(:final detail) => detail,
          RandomDuaLoading(:final previous) => previous,
          RandomDuaFailure() => null,
        },
      ),
    );
    final result = await _getRandom();
    if (isClosed || load != _loads) return;
    emit(switch (result) {
      ApiSuccess(:final data) => RandomDuaLoaded(data),
      ApiFailure(:final failure) => RandomDuaFailure(failure.message),
    });
  }
}
