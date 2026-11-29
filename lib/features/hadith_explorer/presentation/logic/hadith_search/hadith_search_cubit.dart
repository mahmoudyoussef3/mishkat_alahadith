import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../../../domain/entities/hadith_search_result.dart';
import '../../../domain/usecases/search_hadiths_use_case.dart';
import '../hadith_failure_message.dart';

part 'hadith_search_state.dart';

/// Starts the timer a search waits on; tests pass one they fire by hand.
typedef DebounceTimerFactory =
    Timer Function(Duration duration, void Function() callback);

/// Searches the hadiths' English text as the reader types, once typing
/// pauses.
class HadithSearchCubit extends Cubit<HadithSearchState> {
  static const Duration debounce = Duration(milliseconds: 450);

  /// Shorter queries typed are not searched until submitted.
  static const int minQueryLength = 2;
  static const int resultLimit = 50;

  final SearchHadithsUseCase _search;
  final DebounceTimerFactory _startTimer;

  Timer? _pending;
  String _query = '';
  String? _collection;

  /// Counts searches, so only the latest one is shown.
  int _searches = 0;

  HadithSearchCubit(this._search, {DebounceTimerFactory? timer})
    : _startTimer = timer ?? Timer.new,
      super(const HadithSearchIdle());

  /// Searches [query] once typing pauses.
  void queryChanged(String query) {
    _query = query.trim();
    _pending?.cancel();
    if (_query.length < minQueryLength) {
      _searches++;
      emit(HadithSearchIdle(collection: _collection));
      return;
    }
    _pending = _startTimer(debounce, _run);
  }

  /// Searches [query] now, whatever its length.
  Future<void> submit(String query) {
    _query = query.trim();
    return _run();
  }

  /// Searches [collection] from now on (null for all of them), at once
  /// when something was searched or is waiting to be.
  Future<void> selectCollection(String? collection) async {
    if (collection == _collection) return;
    _collection = collection;
    final waiting = _pending?.isActive ?? false;
    if (state is HadithSearchIdle && !waiting) {
      emit(HadithSearchIdle(collection: collection));
      return;
    }
    await _run();
  }

  Future<void> retry() => _run();

  Future<void> _run() async {
    _pending?.cancel();
    final search = ++_searches;
    final query = _query;
    final collection = _collection;
    if (query.isEmpty) {
      emit(HadithSearchIdle(collection: collection));
      return;
    }
    emit(HadithSearchLoading(query: query, collection: collection));
    final result = await _search(
      query,
      collection: collection,
      limit: resultLimit,
    );
    if (isClosed || search != _searches) return;
    emit(switch (result) {
      ApiSuccess(:final data) when data.isEmpty => HadithSearchEmpty(
        query: query,
        collection: collection,
      ),
      ApiSuccess(:final data) => HadithSearchLoaded(
        data,
        collection: collection,
      ),
      ApiFailure(:final failure) => HadithSearchFailure(
        hadithFailureMessage(failure),
        query: query,
        collection: collection,
      ),
    });
  }

  @override
  Future<void> close() {
    _pending?.cancel();
    return super.close();
  }
}
