import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/islamic_names/domain/entities/islamic_name.dart';
import 'package:mishkat_almasabih/features/islamic_names/domain/usecases/get_islamic_name_use_case.dart';

part 'name_detail_state.dart';

/// One name in full.
class NameDetailCubit extends Cubit<NameDetailState> {
  final GetIslamicNameUseCase _getName;

  /// Counts loads, so only the latest one is shown.
  int _loads = 0;

  NameDetailCubit(this._getName) : super(const NameDetailLoading(id: 0));

  /// Loads the name numbered [id]; [preview], the name as a list already
  /// holds it, is shown meanwhile.
  Future<void> load(int id, {IslamicName? preview}) async {
    final load = ++_loads;
    emit(NameDetailLoading(id: id, preview: preview));
    final result = await _getName(id);
    if (isClosed || load != _loads) return;
    emit(switch (result) {
      ApiSuccess(:final data) => NameDetailLoaded(data),
      ApiFailure(:final failure) => NameDetailFailure(
        id: id,
        message: failure.message,
      ),
    });
  }

  /// Loads the name shown, or that failed, again.
  Future<void> retry() => load(state.id);
}
