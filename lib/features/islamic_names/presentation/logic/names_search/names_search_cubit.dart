import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/islamic_names/domain/entities/names_page.dart';
import 'package:mishkat_almasabih/features/islamic_names/domain/usecases/search_islamic_names_use_case.dart';

part 'names_search_state.dart';

/// Searching the names by meaning, transliteration or Arabic.
class NamesSearchCubit extends Cubit<NamesSearchState> {
  static const Duration defaultDebounce = Duration(milliseconds: 400);

  final SearchIslamicNamesUseCase _search;
  final Duration _debounce;

  /// The query whose results may be shown; anything older is dropped.
  String _latestQuery = '';
  Timer? _pending;

  NamesSearchCubit(this._search, {Duration debounce = defaultDebounce})
    : _debounce = debounce,
      super(const NamesSearchIdle());

  /// Searches once typing pauses, so a word typed letter by letter is sent
  /// once rather than once per letter.
  void onQueryChanged(String query) {
    _pending?.cancel();
    if (query.trim().isEmpty) {
      clear();
      return;
    }
    _pending = Timer(_debounce, () => search(query));
  }

  /// Searches at once — for a submitted query or a retry.
  Future<void> search(String query) async {
    _pending?.cancel();
    final trimmed = query.trim();
    _latestQuery = trimmed;
    if (trimmed.isEmpty) {
      emit(const NamesSearchIdle());
      return;
    }
    if (!_search.canSearch(trimmed)) {
      emit(NamesSearchTooShort(trimmed));
      return;
    }

    emit(NamesSearchLoading(trimmed));
    final result = await _search(trimmed);
    if (isClosed || trimmed != _latestQuery) return;

    emit(switch (result) {
      ApiFailure(:final failure) => NamesSearchFailure(
        query: trimmed,
        message: failure.message,
      ),
      ApiSuccess(:final data) when data.isEmpty => NamesSearchEmpty(trimmed),
      ApiSuccess(:final data) => NamesSearchSuccess(
        query: trimmed,
        result: data,
      ),
    });
  }

  void clear() {
    _pending?.cancel();
    _latestQuery = '';
    emit(const NamesSearchIdle());
  }

  @override
  Future<void> close() {
    _pending?.cancel();
    return super.close();
  }
}
