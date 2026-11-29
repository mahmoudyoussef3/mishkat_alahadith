import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../../../domain/entities/hub_reading.dart';
import '../../../domain/entities/hub_study.dart';
import '../../../domain/usecases/quran_hub_use_cases.dart';
import '../../../domain/usecases/quran_study_use_cases.dart';
import '../common/hub_load.dart';

/// The parts of an ayah's study page, each loaded when first opened.
enum AyahStudySection { translations, words, tafsir, similar, reciters }

@immutable
class AyahStudyState {
  final int surah;
  final int ayah;
  final HubLoad<AyahDetail> detail;

  /// Null until the section is first opened.
  final HubLoad<AyahWords>? words;
  final HubLoad<List<AyahTafsir>>? tafsir;
  final HubLoad<MutashabihEntry?>? similar;
  final HubLoad<List<ReciterAyahAudio>>? reciters;

  const AyahStudyState({
    required this.surah,
    required this.ayah,
    this.detail = const HubLoading(),
    this.words,
    this.tafsir,
    this.similar,
    this.reciters,
  });

  AyahStudyState copyWith({
    HubLoad<AyahDetail>? detail,
    HubLoad<AyahWords>? words,
    HubLoad<List<AyahTafsir>>? tafsir,
    HubLoad<MutashabihEntry?>? similar,
    HubLoad<List<ReciterAyahAudio>>? reciters,
  }) => AyahStudyState(
    surah: surah,
    ayah: ayah,
    detail: detail ?? this.detail,
    words: words ?? this.words,
    tafsir: tafsir ?? this.tafsir,
    similar: similar ?? this.similar,
    reciters: reciters ?? this.reciters,
  );
}

/// One ayah studied in depth: every translation, its words, every tafsir,
/// the verses it resembles, and every reciter's recitation of it.
class AyahStudyCubit extends Cubit<AyahStudyState> {
  final GetAyahDetailUseCase _getDetail;
  final GetAyahWordsUseCase _getWords;
  final GetAyahTafsirUseCase _getTafsir;
  final GetAyahMutashabihatUseCase _getSimilar;
  final GetAyahRecitationsUseCase _getReciters;

  AyahStudyCubit(
    this._getDetail,
    this._getWords,
    this._getTafsir,
    this._getSimilar,
    this._getReciters,
  ) : super(const AyahStudyState(surah: 1, ayah: 1));

  Future<void> open(int surah, int ayah) async {
    emit(AyahStudyState(surah: surah, ayah: ayah));
    await _loadDetail();
  }

  Future<void> retryDetail() => _loadDetail();

  /// Loads [section] the first time it is opened, or again after a failure.
  Future<void> openSection(AyahStudySection section, {bool force = false}) {
    final s = state;
    bool needed(HubLoad<Object?>? load) =>
        force || load == null || load is HubLoadFailed;
    return switch (section) {
      AyahStudySection.translations => Future.value(),
      AyahStudySection.words when needed(s.words) => _run(
        () => _getWords(s.surah, s.ayah),
        (load) => state.copyWith(words: load),
      ),
      AyahStudySection.tafsir when needed(s.tafsir) => _run(
        () => _getTafsir(s.surah, s.ayah),
        (load) => state.copyWith(tafsir: load),
      ),
      AyahStudySection.similar when needed(s.similar) => _run(
        () => _getSimilar(s.surah, s.ayah),
        (load) => state.copyWith(similar: load),
      ),
      AyahStudySection.reciters when needed(s.reciters) => _run(
        () => _getReciters(s.surah, s.ayah),
        (load) => state.copyWith(reciters: load),
      ),
      _ => Future.value(),
    };
  }

  Future<void> _loadDetail() => _run(
    () => _getDetail(state.surah, state.ayah),
    (load) => state.copyWith(detail: load),
  );

  /// Runs [fetch], showing its progress through [apply] — unless another
  /// ayah was opened meanwhile.
  Future<void> _run<T>(
    Future<ApiResult<T>> Function() fetch,
    AyahStudyState Function(HubLoad<T> load) apply,
  ) async {
    final key = (state.surah, state.ayah);
    emit(apply(HubLoading<T>()));
    final result = await fetch();
    if (isClosed || key != (state.surah, state.ayah)) return;
    emit(
      apply(switch (result) {
        ApiSuccess(:final data) => HubLoaded<T>(data),
        ApiFailure(:final failure) => HubLoadFailed<T>(failure.message),
      }),
    );
  }
}
