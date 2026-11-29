import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/domain/entities/asma_random_name.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/domain/usecases/get_random_asma_name_use_case.dart';

part 'asma_random_state.dart';

/// The name of the moment on the names home.
class AsmaRandomCubit extends Cubit<AsmaRandomState> {
  final GetRandomAsmaNameUseCase _getRandom;

  /// Counts loads, so only the latest one is shown.
  int _loads = 0;

  AsmaRandomCubit(this._getRandom) : super(const AsmaRandomLoading());

  /// Picks another name. The one shown stays while the next loads.
  Future<void> load() async {
    final load = ++_loads;
    emit(
      AsmaRandomLoading(
        previous: switch (state) {
          AsmaRandomLoaded(:final random) => random,
          AsmaRandomLoading(:final previous) => previous,
          AsmaRandomFailure() => null,
        },
      ),
    );
    final result = await _getRandom();
    if (isClosed || load != _loads) return;
    emit(switch (result) {
      ApiSuccess(:final data) => AsmaRandomLoaded(data),
      ApiFailure(:final failure) => AsmaRandomFailure(failure.message),
    });
  }
}
