import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/islamic_names/domain/entities/islamic_name.dart';
import 'package:mishkat_almasabih/features/islamic_names/domain/usecases/get_random_islamic_name_use_case.dart';

part 'random_name_state.dart';

/// The name suggested at random on top of the names home.
class RandomNameCubit extends Cubit<RandomNameState> {
  final GetRandomIslamicNameUseCase _getRandom;

  /// Counts loads, so only the latest one is shown.
  int _loads = 0;

  RandomNameCubit(this._getRandom) : super(const RandomNameLoading());

  /// Suggests another name. The one shown stays while the next loads.
  Future<void> load() async {
    final load = ++_loads;
    final gender = state.gender;
    emit(
      RandomNameLoading(
        gender: gender,
        previous: switch (state) {
          RandomNameLoaded(:final name) => name,
          RandomNameLoading(:final previous) => previous,
          RandomNameFailure() => null,
        },
      ),
    );
    final result = await _getRandom(gender: gender);
    if (isClosed || load != _loads) return;
    emit(switch (result) {
      ApiSuccess(:final data) => RandomNameLoaded(name: data, gender: gender),
      ApiFailure(:final failure) => RandomNameFailure(
        message: failure.message,
        gender: gender,
      ),
    });
  }

  /// Suggests a name for a boy, a girl, or either when [gender] is null.
  Future<void> setGender(NameGender? gender) async {
    if (gender == state.gender) return;
    // A name of the other gender is not kept on screen.
    _loads++;
    emit(RandomNameLoading(gender: gender));
    await load();
  }
}
