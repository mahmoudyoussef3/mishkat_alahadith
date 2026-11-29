import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/islamic_names/domain/entities/islamic_name.dart';
import 'package:mishkat_almasabih/features/islamic_names/domain/entities/name_origins.dart';
import 'package:mishkat_almasabih/features/islamic_names/domain/usecases/get_islamic_names_use_case.dart';

part 'names_list_state.dart';

/// The browsable names list: filtered by gender and origin, a page at a
/// time.
class NamesListCubit extends Cubit<NamesListState> {
  final GetIslamicNamesUseCase _getNames;

  /// Counts first-page loads, so only the latest filter's names are shown
  /// and a page asked for under an older filter is dropped.
  int _loads = 0;

  NamesListCubit(this._getNames)
    : super(
        const NamesListLoading(
          filter: NamesFilter(),
          origins: NameOrigins.known,
        ),
      );

  /// Loads the first page under the current filter.
  Future<void> load() => _loadFirstPage(state.filter);

  /// [gender] null lists every name.
  Future<void> setGender(NameGender? gender) async {
    if (gender == state.filter.gender) return;
    await _loadFirstPage(
      NamesFilter(gender: gender, origin: state.filter.origin),
    );
  }

  /// [origin] null lists every origin.
  Future<void> setOrigin(String? origin) async {
    if (origin == state.filter.origin) return;
    await _loadFirstPage(
      NamesFilter(gender: state.filter.gender, origin: origin),
    );
  }

  /// Appends the next page, once the list nears its end. Does nothing while
  /// a page loads or when none is left.
  Future<void> loadMore() async {
    final current = state;
    if (current is! NamesListLoaded ||
        !current.hasMore ||
        current.loadingMore) {
      return;
    }
    final load = _loads;
    emit(current.copyWith(loadingMore: true, clearLoadMoreError: true));
    final result = await _getNames(
      gender: current.filter.gender,
      origin: current.filter.origin,
      page: current.page + 1,
    );
    if (isClosed || load != _loads) return;
    switch (result) {
      case ApiSuccess(:final data):
        final shown = {for (final name in current.names) name.id};
        final names = [
          ...current.names,
          for (final name in data.names)
            if (shown.add(name.id)) name,
        ];
        emit(
          NamesListLoaded(
            filter: current.filter,
            origins: NameOrigins.withSeen(data.names, offered: current.origins),
            names: names,
            total: data.total,
            page: data.page,
            // An empty page ends the list even if the count says otherwise.
            hasMore: data.hasMore && data.names.isNotEmpty,
          ),
        );
      case ApiFailure(:final failure):
        emit(
          current.copyWith(loadingMore: false, loadMoreError: failure.message),
        );
    }
  }

  Future<void> _loadFirstPage(NamesFilter filter) async {
    final load = ++_loads;
    final origins = state.origins;
    emit(NamesListLoading(filter: filter, origins: origins));
    final result = await _getNames(
      gender: filter.gender,
      origin: filter.origin,
    );
    if (isClosed || load != _loads) return;
    emit(switch (result) {
      ApiSuccess(:final data) when data.names.isEmpty => NamesListEmpty(
        filter: filter,
        origins: origins,
      ),
      ApiSuccess(:final data) => NamesListLoaded(
        filter: filter,
        origins: NameOrigins.withSeen(data.names, offered: origins),
        names: data.names,
        total: data.total,
        page: data.page,
        hasMore: data.hasMore,
      ),
      ApiFailure(:final failure) => NamesListFailure(
        filter: filter,
        origins: origins,
        message: failure.message,
      ),
    });
  }
}
