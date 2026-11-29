import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../../../domain/entities/hub_reading.dart';
import '../../../domain/usecases/quran_hub_use_cases.dart';

part 'hub_search_state.dart';

/// Searching the Quran's translations and transliteration as the listener
/// types, after a short pause.
class HubSearchCubit extends Cubit<HubSearchState> {
  static const Duration debounce = Duration(milliseconds: 450);

  final SearchHubQuranUseCase _search;
  Timer? _timer;
  int _searches = 0;

  HubSearchCubit(this._search)
    : super(
        const HubSearchIdle(
          query: '',
          translation: QuranTranslation.sahihInternational,
        ),
      );

  /// Searches [query] once typing pauses.
  void onQueryChanged(String query) {
    _timer?.cancel();
    final trimmed = query.trim();
    if (trimmed.length < SearchHubQuranUseCase.minLength) {
      _searches++;
      emit(HubSearchIdle(query: trimmed, translation: state.translation));
      return;
    }
    _timer = Timer(debounce, () => _run(trimmed, state.translation));
  }

  /// Searches [query] now.
  Future<void> submit(String query) {
    _timer?.cancel();
    return _run(query.trim(), state.translation);
  }

  /// Null searches every translation.
  Future<void> setTranslation(QuranTranslation? translation) {
    _timer?.cancel();
    if (state.query.length < SearchHubQuranUseCase.minLength) {
      emit(HubSearchIdle(query: state.query, translation: translation));
      return Future.value();
    }
    return _run(state.query, translation);
  }

  Future<void> retry() => _run(state.query, state.translation);

  Future<void> _run(String query, QuranTranslation? translation) async {
    if (query.length < SearchHubQuranUseCase.minLength) return;
    final search = ++_searches;
    emit(HubSearchLoading(query: query, translation: translation));
    final result = await _search(query, translation: translation);
    if (isClosed || search != _searches) return;
    emit(switch (result) {
      ApiSuccess(:final data) => HubSearchResultsState(
        query: query,
        translation: translation,
        hits: data.hits,
      ),
      ApiFailure(:final failure) => HubSearchFailure(
        query: query,
        translation: translation,
        message: failure.message,
      ),
    });
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
