import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../../../domain/entities/hadith_page.dart';
import '../../../domain/entities/ummah_hadith.dart';
import '../../../domain/usecases/get_hadith_collection_page_use_case.dart';
import '../hadith_failure_message.dart';

part 'hadith_collection_state.dart';

/// One collection's hadiths, read a page at a time as the list scrolls.
class HadithCollectionCubit extends Cubit<HadithCollectionState> {
  static const int pageSize = 30;

  final GetHadithCollectionPageUseCase _getPage;

  /// Counts first-page loads; a page read for an older one is dropped.
  int _loads = 0;
  String? _collection;

  HadithCollectionCubit(this._getPage) : super(const HadithCollectionLoading());

  /// Reads the first page of [collection].
  Future<void> load(String collection) {
    _collection = collection;
    return refresh();
  }

  /// Reads the first page again. What is shown stays while it loads; a
  /// failure replaces it with the error and a retry.
  Future<void> refresh() async {
    final collection = _collection;
    if (collection == null) return;
    final load = ++_loads;
    if (state is! HadithCollectionLoaded) emit(const HadithCollectionLoading());
    final result = await _getPage(collection, page: 1, limit: pageSize);
    if (isClosed || load != _loads) return;
    emit(switch (result) {
      ApiSuccess(:final data) when data.hadiths.isEmpty =>
        const HadithCollectionEmpty(),
      ApiSuccess(:final data) => HadithCollectionLoaded.first(data),
      ApiFailure(:final failure) => HadithCollectionFailure(
        hadithFailureMessage(failure),
      ),
    });
  }

  /// Reads the next page as the list nears its end, unless one is being
  /// read, none is left, or the last attempt failed (then only
  /// [retryLoadMore] tries again, so scrolling does not repeat a refused
  /// request).
  Future<void> loadMore() async {
    final current = state;
    if (current is HadithCollectionLoaded && current.loadMoreError != null) {
      return;
    }
    await _loadNext();
  }

  /// Tries the page that failed to load again.
  Future<void> retryLoadMore() => _loadNext();

  Future<void> _loadNext() async {
    final current = state;
    final collection = _collection;
    if (collection == null ||
        current is! HadithCollectionLoaded ||
        !current.hasMore ||
        current.isLoadingMore) {
      return;
    }
    final load = _loads;
    final loading = current.loadingMore();
    emit(loading);
    final result = await _getPage(
      collection,
      page: current.page + 1,
      limit: pageSize,
    );
    // Dropped when anything replaced the list meanwhile, such as a refresh
    // that started before this page was asked for.
    if (isClosed || load != _loads || !identical(state, loading)) return;
    emit(switch (result) {
      ApiSuccess(:final data) => loading.append(data),
      ApiFailure(:final failure) => loading.loadMoreFailed(
        hadithFailureMessage(failure),
      ),
    });
  }
}
