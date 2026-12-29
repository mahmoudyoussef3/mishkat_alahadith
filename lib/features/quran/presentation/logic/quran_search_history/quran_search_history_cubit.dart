import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/quran/domain/repos/quran_search_history_repo.dart';
import 'package:mishkat_almasabih/features/quran/domain/usecases/quran_search_history_use_case.dart';

typedef QuranSearchHistoryState =
    ({Map<QuranSearchScope, List<String>> entries, String? error});

class QuranSearchHistoryCubit extends Cubit<QuranSearchHistoryState> {
  QuranSearchHistoryCubit(this._history)
    : super((entries: const {}, error: null));

  final QuranSearchHistoryUseCase _history;

  Future<void> load() => Future.wait([
    for (final scope in QuranSearchScope.values)
      _apply(scope, _history.read(scope)),
  ]);

  Future<void> record(QuranSearchScope scope, String query) =>
      _apply(scope, _history.record(scope, query));

  Future<void> clear(QuranSearchScope scope) =>
      _apply(scope, _history.clear(scope));

  Future<void> _apply(
    QuranSearchScope scope,
    Future<ApiResult<List<String>>> operation,
  ) async {
    final result = await operation;
    if (isClosed) return;
    emit(switch (result) {
      ApiSuccess(:final data) => (
        entries: Map.unmodifiable({...state.entries, scope: data}),
        error: null,
      ),
      ApiFailure(:final failure) => (
        entries: state.entries,
        error: failure.message,
      ),
    });
  }
}
