import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../../../domain/entities/hub_listening.dart';
import '../../../domain/entities/hub_reading.dart';
import '../../../domain/usecases/quran_hub_preferences_use_cases.dart';
import '../../../domain/usecases/quran_hub_use_cases.dart';

part 'surah_reader_state.dart';

/// A surah read verse by verse: the Arabic in the chosen script, with a
/// translation, transliteration and each verse's audio from the listener's
/// reciter.
class SurahReaderCubit extends Cubit<SurahReaderState> {
  final GetReadingPreferencesUseCase _getPreferences;
  final SaveReadingPreferencesUseCase _savePreferences;
  final GetSurahReadingUseCase _getReading;

  int _surah = 1;
  int? _reciterId;
  int _loads = 0;

  SurahReaderCubit(this._getPreferences, this._savePreferences, this._getReading)
    : super(const SurahReaderLoading(ReadingPreferences.defaults));

  /// Opens [surah], each verse carrying [reciterId]'s audio.
  Future<void> open(int surah, {int? reciterId}) async {
    _surah = surah;
    _reciterId = reciterId;
    final preferences = switch (await _getPreferences()) {
      ApiSuccess(:final data) => data,
      ApiFailure() => ReadingPreferences.defaults,
    };
    if (isClosed) return;
    await _load(preferences);
  }

  Future<void> retry() => _load(state.preferences);

  Future<void> setScript(QuranScript script) =>
      _update(state.preferences.copyWith(script: script), reload: true);

  Future<void> setTranslation(QuranTranslation translation) => _update(
    state.preferences.copyWith(translation: translation, showTranslation: true),
    reload: true,
  );

  Future<void> toggleTranslation() => _update(
    state.preferences.copyWith(
      showTranslation: !state.preferences.showTranslation,
    ),
  );

  Future<void> toggleTransliteration() => _update(
    state.preferences.copyWith(
      showTransliteration: !state.preferences.showTransliteration,
    ),
  );

  Future<void> setArabicScale(double scale) =>
      _update(state.preferences.copyWith(arabicScale: scale));

  Future<void> _update(
    ReadingPreferences preferences, {
    bool reload = false,
  }) async {
    if (preferences == state.preferences) return;
    await _savePreferences(preferences);
    if (isClosed) return;
    final current = state;
    if (reload || current is! SurahReaderReady) {
      await _load(preferences);
    } else {
      emit(SurahReaderReady(preferences, current.reading));
    }
  }

  Future<void> _load(ReadingPreferences preferences) async {
    final load = ++_loads;
    final previous = switch (state) {
      SurahReaderReady(:final reading) => reading,
      _ => null,
    };
    emit(SurahReaderLoading(preferences, previous: previous));
    final result = await _getReading(
      _surah,
      script: preferences.script,
      translation: preferences.translation,
      reciterId: _reciterId,
    );
    if (isClosed || load != _loads) return;
    emit(switch (result) {
      ApiSuccess(:final data) => SurahReaderReady(preferences, data),
      ApiFailure(:final failure) => SurahReaderFailure(
        preferences,
        failure.message,
      ),
    });
  }
}
