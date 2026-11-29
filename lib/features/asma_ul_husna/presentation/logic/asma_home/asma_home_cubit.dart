import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/domain/entities/asma_ul_husna.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/domain/usecases/get_asma_ul_husna_use_case.dart';

part 'asma_home_state.dart';

/// All 99 names and the hadith on learning them, for the names home.
class AsmaHomeCubit extends Cubit<AsmaHomeState> {
  final GetAsmaUlHusnaUseCase _getAll;

  /// Counts loads, so only the latest one is shown.
  int _loads = 0;

  AsmaHomeCubit(this._getAll) : super(const AsmaHomeLoading());

  /// Loads the names; ones already shown stay while they reload.
  Future<void> load() async {
    final load = ++_loads;
    if (state is! AsmaHomeLoaded) emit(const AsmaHomeLoading());
    final result = await _getAll();
    if (isClosed || load != _loads) return;
    emit(switch (result) {
      ApiSuccess(:final data) when data.names.isEmpty => const AsmaHomeEmpty(),
      ApiSuccess(:final data) => AsmaHomeLoaded(data),
      ApiFailure(:final failure) => AsmaHomeFailure(failure.message),
    });
  }
}
