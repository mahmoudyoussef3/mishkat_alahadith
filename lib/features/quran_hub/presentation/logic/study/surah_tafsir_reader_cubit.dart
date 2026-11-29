import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../../../domain/entities/hub_study.dart';
import '../../../domain/usecases/quran_study_use_cases.dart';
import '../common/hub_load.dart';

@immutable
class SurahTafsirReaderState {
  final int surah;
  final HubLoad<List<TafsirSource>> sources;
  final TafsirSource? selected;
  final HubLoad<SurahTafsir> tafsir;

  const SurahTafsirReaderState({
    required this.surah,
    this.sources = const HubLoading(),
    this.selected,
    this.tafsir = const HubLoading(),
  });

  SurahTafsirReaderState copyWith({
    HubLoad<List<TafsirSource>>? sources,
    TafsirSource? selected,
    HubLoad<SurahTafsir>? tafsir,
  }) => SurahTafsirReaderState(
    surah: surah,
    sources: sources ?? this.sources,
    selected: selected ?? this.selected,
    tafsir: tafsir ?? this.tafsir,
  );
}

/// A whole surah's tafsir, from the source the reader picks.
class SurahTafsirReaderCubit extends Cubit<SurahTafsirReaderState> {
  final GetTafsirSourcesUseCase _getSources;
  final GetSurahTafsirUseCase _getTafsir;
  int _loads = 0;

  SurahTafsirReaderCubit(this._getSources, this._getTafsir)
    : super(const SurahTafsirReaderState(surah: 1));

  /// Opens [surah] in [sourceKey], or the first (Arabic) source.
  Future<void> open(int surah, {String? sourceKey}) async {
    emit(SurahTafsirReaderState(surah: surah));
    final result = await _getSources();
    if (isClosed) return;
    switch (result) {
      case ApiSuccess(:final data) when data.isNotEmpty:
        final selected =
            data.where((s) => s.key == sourceKey).firstOrNull ?? data.first;
        emit(state.copyWith(sources: HubLoaded(data), selected: selected));
        await _loadTafsir();
      case ApiSuccess():
        emit(
          state.copyWith(
            sources: const HubLoadFailed('لا توجد مصادر تفسير متاحة'),
          ),
        );
      case ApiFailure(:final failure):
        emit(state.copyWith(sources: HubLoadFailed(failure.message)));
    }
  }

  Future<void> select(TafsirSource source) async {
    if (source == state.selected) return;
    emit(state.copyWith(selected: source));
    await _loadTafsir();
  }

  Future<void> retry() =>
      state.selected == null ? open(state.surah) : _loadTafsir();

  Future<void> _loadTafsir() async {
    final source = state.selected;
    if (source == null) return;
    final load = ++_loads;
    emit(state.copyWith(tafsir: const HubLoading()));
    final result = await _getTafsir(state.surah, source.key);
    if (isClosed || load != _loads) return;
    emit(
      state.copyWith(
        tafsir: switch (result) {
          ApiSuccess(:final data) => HubLoaded(data),
          ApiFailure(:final failure) => HubLoadFailed(failure.message),
        },
      ),
    );
  }
}
