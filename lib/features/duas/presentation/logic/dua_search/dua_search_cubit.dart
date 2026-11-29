import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/duas/domain/entities/dua_search_results.dart';
import 'package:mishkat_almasabih/features/duas/domain/usecases/search_duas_use_case.dart';

part 'dua_search_state.dart';

/// Searches the duas as the reader types, in English or Arabic.
class DuaSearchCubit extends Cubit<DuaSearchState> {
  static const Duration defaultDebounce = Duration(milliseconds: 350);

  /// The service refuses a search without a usable query.
  static const String invalidQueryMessage = 'اكتب كلمة أوضح للبحث';

  final SearchDuasUseCase _search;
  final Duration _debounce;

  /// The query whose results may be shown; anything older is dropped.
  String _latestQuery = '';
  Timer? _pending;

  DuaSearchCubit(this._search, {Duration debounce = defaultDebounce})
    : _debounce = debounce,
      super(const DuaSearchIdle());

  /// Searches once typing pauses, rather than once per letter.
  void onQueryChanged(String query) {
    _pending?.cancel();
    _pending = Timer(_debounce, () => search(query));
  }

  /// Searches at once — for a submitted query or a retry.
  Future<void> search(String query) async {
    _pending?.cancel();
    final trimmed = query.trim();
    _latestQuery = trimmed;
    if (!_search.canSearch(trimmed)) {
      emit(const DuaSearchIdle());
      return;
    }

    emit(DuaSearchLoading(trimmed));
    final result = await _search(trimmed);
    if (isClosed || trimmed != _latestQuery) return;

    emit(switch (result) {
      ApiFailure(failure: ServerFailure(statusCode: 400)) => DuaSearchFailure(
        query: trimmed,
        message: invalidQueryMessage,
      ),
      ApiFailure(:final failure) => DuaSearchFailure(
        query: trimmed,
        message: failure.message,
      ),
      ApiSuccess(:final data) when data.isEmpty => DuaSearchEmpty(trimmed),
      ApiSuccess(:final data) => DuaSearchSuccess(data),
    });
  }

  void clear() {
    _pending?.cancel();
    _latestQuery = '';
    emit(const DuaSearchIdle());
  }

  @override
  Future<void> close() {
    _pending?.cancel();
    return super.close();
  }
}
