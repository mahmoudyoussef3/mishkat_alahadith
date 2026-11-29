import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../../../domain/entities/ummah_hadith.dart';
import '../../../domain/usecases/get_random_hadith_use_case.dart';
import '../hadith_failure_message.dart';

part 'random_hadith_state.dart';

/// The hadith picked at random on the explorer home, from all collections
/// or the one chosen.
class RandomHadithCubit extends Cubit<RandomHadithState> {
  final GetRandomHadithUseCase _getRandom;

  /// Counts loads, so only the latest one is shown.
  int _loads = 0;

  RandomHadithCubit(this._getRandom) : super(const RandomHadithLoading());

  /// Picks another hadith from the chosen collection. The one shown stays
  /// while the next loads.
  Future<void> load() => _pick(state.collection);

  /// Picks from [collection] from now on (null for all of them).
  Future<void> selectCollection(String? collection) async {
    if (collection == state.collection && state is! RandomHadithFailure) {
      return;
    }
    await _pick(collection);
  }

  Future<void> _pick(String? collection) async {
    final load = ++_loads;
    final current = state;
    emit(
      RandomHadithLoading(
        collection: collection,
        previous: switch (current) {
          RandomHadithLoaded(:final hadith) => hadith,
          RandomHadithLoading(:final previous) => previous,
          RandomHadithFailure() => null,
        },
      ),
    );
    final result = await _getRandom(collection: collection);
    if (isClosed || load != _loads) return;
    emit(switch (result) {
      ApiSuccess(:final data) => RandomHadithLoaded(
        data,
        collection: collection,
      ),
      ApiFailure(:final failure) => RandomHadithFailure(
        hadithFailureMessage(failure),
        collection: collection,
      ),
    });
  }
}
