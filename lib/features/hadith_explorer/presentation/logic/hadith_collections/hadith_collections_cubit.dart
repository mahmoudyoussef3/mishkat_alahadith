import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../../../domain/entities/hadith_collections_overview.dart';
import '../../../domain/usecases/get_hadith_collections_use_case.dart';
import '../hadith_failure_message.dart';

part 'hadith_collections_state.dart';

/// The hadith collections on the explorer home.
class HadithCollectionsCubit extends Cubit<HadithCollectionsState> {
  final GetHadithCollectionsUseCase _getCollections;

  /// Counts loads, so only the latest one is shown.
  int _loads = 0;

  HadithCollectionsCubit(this._getCollections)
    : super(const HadithCollectionsLoading());

  /// Loads the collections; those shown stay while they reload.
  Future<void> load() async {
    final load = ++_loads;
    if (state is! HadithCollectionsLoaded) {
      emit(const HadithCollectionsLoading());
    }
    final result = await _getCollections();
    if (isClosed || load != _loads) return;
    emit(switch (result) {
      ApiSuccess(:final data) => HadithCollectionsLoaded(data),
      ApiFailure(:final failure) => HadithCollectionsFailure(
        hadithFailureMessage(failure),
      ),
    });
  }
}
