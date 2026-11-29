import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../../../domain/entities/hub_study.dart';
import '../../../domain/usecases/quran_study_use_cases.dart';
import '../common/hub_load.dart';

/// The revision home for the huffaz: what the dataset holds, and a
/// random "which verse is it?" card whose answer is revealed on demand.
@immutable
class MutashabihatHomeState {
  final HubLoad<MutashabihatOverview> overview;
  final HubLoad<MutashabihEntry> card;

  /// Whether the card's similar verses are shown.
  final bool revealed;

  const MutashabihatHomeState({
    this.overview = const HubLoading(),
    this.card = const HubLoading(),
    this.revealed = false,
  });

  MutashabihatHomeState copyWith({
    HubLoad<MutashabihatOverview>? overview,
    HubLoad<MutashabihEntry>? card,
    bool? revealed,
  }) => MutashabihatHomeState(
    overview: overview ?? this.overview,
    card: card ?? this.card,
    revealed: revealed ?? this.revealed,
  );
}

class MutashabihatHomeCubit extends Cubit<MutashabihatHomeState> {
  final GetMutashabihatOverviewUseCase _getOverview;
  final GetRandomMutashabihUseCase _getRandom;
  int _draws = 0;

  MutashabihatHomeCubit(this._getOverview, this._getRandom)
    : super(const MutashabihatHomeState());

  Future<void> load() async {
    await Future.wait([_loadOverview(), drawCard()]);
  }

  Future<void> _loadOverview() async {
    emit(state.copyWith(overview: const HubLoading()));
    final result = await _getOverview();
    if (isClosed) return;
    emit(
      state.copyWith(
        overview: switch (result) {
          ApiSuccess(:final data) => HubLoaded(data),
          ApiFailure(:final failure) => HubLoadFailed(failure.message),
        },
      ),
    );
  }

  /// Another random verse, its answer hidden.
  Future<void> drawCard() async {
    final draw = ++_draws;
    emit(
      state.copyWith(
        card: HubLoading(previous: state.card.dataOrNull),
        revealed: false,
      ),
    );
    final result = await _getRandom();
    if (isClosed || draw != _draws) return;
    emit(
      state.copyWith(
        card: switch (result) {
          ApiSuccess(:final data) => HubLoaded(data),
          ApiFailure(:final failure) => HubLoadFailed(failure.message),
        },
      ),
    );
  }

  void reveal() => emit(state.copyWith(revealed: true));
}

/// One surah's similar verses, a page at a time.
@immutable
sealed class SurahMutashabihatState {
  const SurahMutashabihatState();
}

final class SurahMutashabihatLoading extends SurahMutashabihatState {
  const SurahMutashabihatLoading();
}

final class SurahMutashabihatReady extends SurahMutashabihatState {
  final List<MutashabihEntry> entries;
  final int total;
  final int page;
  final bool hasMore;
  final bool loadingMore;

  /// A failed page after the first, shown under the list.
  final String? moreError;

  const SurahMutashabihatReady({
    required this.entries,
    required this.total,
    required this.page,
    required this.hasMore,
    this.loadingMore = false,
    this.moreError,
  });

  SurahMutashabihatReady copyWith({
    List<MutashabihEntry>? entries,
    int? total,
    int? page,
    bool? hasMore,
    bool? loadingMore,
    String? Function()? moreError,
  }) => SurahMutashabihatReady(
    entries: entries ?? this.entries,
    total: total ?? this.total,
    page: page ?? this.page,
    hasMore: hasMore ?? this.hasMore,
    loadingMore: loadingMore ?? this.loadingMore,
    moreError: moreError != null ? moreError() : this.moreError,
  );
}

final class SurahMutashabihatFailure extends SurahMutashabihatState {
  final String message;

  const SurahMutashabihatFailure(this.message);
}

class SurahMutashabihatCubit extends Cubit<SurahMutashabihatState> {
  final GetSurahMutashabihatUseCase _getPage;
  int _surah = 1;
  int _loads = 0;

  SurahMutashabihatCubit(this._getPage)
    : super(const SurahMutashabihatLoading());

  Future<void> open(int surah) async {
    _surah = surah;
    final load = ++_loads;
    emit(const SurahMutashabihatLoading());
    final result = await _getPage(surah);
    if (isClosed || load != _loads) return;
    emit(switch (result) {
      ApiSuccess(:final data) => SurahMutashabihatReady(
        entries: data.entries,
        total: data.total,
        page: data.page,
        hasMore: data.hasMore,
      ),
      ApiFailure(:final failure) => SurahMutashabihatFailure(failure.message),
    });
  }

  Future<void> retry() => open(_surah);

  Future<void> loadMore() async {
    final current = state;
    if (current is! SurahMutashabihatReady ||
        !current.hasMore ||
        current.loadingMore) {
      return;
    }
    final load = _loads;
    emit(current.copyWith(loadingMore: true, moreError: () => null));
    final result = await _getPage(_surah, page: current.page + 1);
    if (isClosed || load != _loads) return;
    final now = state;
    if (now is! SurahMutashabihatReady) return;
    emit(switch (result) {
      ApiSuccess(:final data) => now.copyWith(
        entries: [...now.entries, ...data.entries],
        page: data.page,
        hasMore: data.hasMore,
        loadingMore: false,
      ),
      ApiFailure(:final failure) => now.copyWith(
        loadingMore: false,
        moreError: () => failure.message,
      ),
    });
  }
}
