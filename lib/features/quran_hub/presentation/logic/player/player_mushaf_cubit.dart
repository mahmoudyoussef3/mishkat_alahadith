import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/quran/domain/entities/mushaf_reader_settings.dart';
import 'package:mishkat_almasabih/features/quran/domain/entities/quran_flowing_page.dart';
import 'package:mishkat_almasabih/features/quran/domain/entities/quran_surah.dart';
import 'package:mishkat_almasabih/features/quran/domain/usecases/get_flowing_page_use_case.dart';
import 'package:mishkat_almasabih/features/quran/domain/usecases/get_mushaf_settings_use_case.dart';
import 'package:mishkat_almasabih/features/quran/domain/usecases/get_surahs_use_case.dart';

sealed class PlayerMushafState {
  const PlayerMushafState();
}

final class PlayerMushafLoading extends PlayerMushafState {
  const PlayerMushafLoading();
}

final class PlayerMushafFailure extends PlayerMushafState {
  const PlayerMushafFailure(this.message);

  final String message;
}

final class PlayerMushafReady extends PlayerMushafState {
  const PlayerMushafReady(this.sections, this.settings);

  final List<QuranFlowingSection> sections;
  final MushafReaderSettings settings;
}

class PlayerMushafCubit extends Cubit<PlayerMushafState> {
  PlayerMushafCubit(this._getSurahs, this._getSettings, this._getPage)
    : super(const PlayerMushafLoading());

  final GetSurahsUseCase _getSurahs;
  final GetMushafSettingsUseCase _getSettings;
  final GetFlowingPageUseCase _getPage;

  // Each cubit belongs to one keyed surah panel.
  Future<void> load(int number) async {
    emit(const PlayerMushafLoading());
    final (index, preferences) = await (_getSurahs(), _getSettings()).wait;
    if (isClosed) return;
    final surah = switch (index) {
      ApiSuccess(:final data) => QuranSurah.numbered(data, number),
      ApiFailure() => null,
    };
    if (surah == null) {
      emit(
        PlayerMushafFailure(switch (index) {
          ApiFailure(:final failure) => failure.message,
          ApiSuccess() => const UnexpectedFailure().message,
        }),
      );
      return;
    }

    final settings = switch (preferences) {
      ApiSuccess(:final data) => data,
      ApiFailure() => MushafReaderSettings.defaults,
    };
    final pages =
        await [
          for (var page = surah.startPage; page <= surah.endPage; page++)
            _getPage(page, includeNaturalMadd: settings.naturalMaddEnabled),
        ].wait;
    if (isClosed) return;

    final sections = <QuranFlowingSection>[];
    for (final result in pages) {
      switch (result) {
        case ApiFailure(:final failure):
          emit(PlayerMushafFailure(failure.message));
          return;
        case ApiSuccess(:final data):
          sections.addAll(
            data.sections.where((section) => section.surah.number == number),
          );
      }
    }
    if (sections.isEmpty) {
      emit(PlayerMushafFailure(const UnexpectedFailure().message));
      return;
    }
    emit(PlayerMushafReady(List.unmodifiable(sections), settings));
  }
}
