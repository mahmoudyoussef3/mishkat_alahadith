import 'dart:async';

import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/quran/domain/usecases/save_last_read_use_case.dart';
import 'package:mishkat_almasabih/features/quran_wird/domain/usecases/wird_progress_use_cases.dart';

import '../../../domain/entities/hub_audio.dart';
import '../../../domain/entities/hub_catalog.dart';
import '../../../domain/entities/hub_reading.dart';
import '../../../domain/usecases/quran_hub_use_cases.dart';
import '../common/hub_load.dart';

/// The surahs and reciters every hub screen lists, and the library's stats.
class QuranCatalog {
  final List<HubSurah> surahs;
  final List<HubReciter> reciters;

  /// Null when only the stats failed: the catalogue still opens.
  final QuranLibraryInfo? info;

  const QuranCatalog({required this.surahs, required this.reciters, this.info});

  HubSurah? surah(int? number) => HubSurah.numbered(surahs, number);

  HubReciter? reciter(int? id) => HubReciter.withId(reciters, id);
}

class QuranCatalogCubit extends HubLoadCubit<QuranCatalog> {
  final GetHubSurahsUseCase _getSurahs;
  final GetHubRecitersUseCase _getReciters;
  final GetQuranLibraryInfoUseCase _getInfo;

  QuranCatalogCubit(this._getSurahs, this._getReciters, this._getInfo);

  @override
  Future<ApiResult<QuranCatalog>> fetch() async {
    final (surahs, reciters, info) =
        await (_getSurahs(), _getReciters(), _getInfo()).wait;
    return switch ((surahs, reciters)) {
      (ApiSuccess(data: final s), ApiSuccess(data: final r)) =>
        ApiResult.success(
          QuranCatalog(
            surahs: s,
            reciters: r,
            info: switch (info) {
              ApiSuccess(:final data) => data,
              ApiFailure() => null,
            },
          ),
        ),
      (ApiFailure(:final failure), _) ||
      (_, ApiFailure(:final failure)) => ApiResult.failure(failure),
    };
  }
}

/// The daily ayah shared with widgets and reminders.
class FeaturedAyahCubit extends HubLoadCubit<FeaturedAyah> {
  final GetFeaturedAyahUseCase _getFeatured;

  FeaturedAyahCubit(this._getFeatured);

  @override
  Future<ApiResult<FeaturedAyah>> fetch() => _getFeatured();

  Future<ApiResult<List<ReciterAyahAudio>>> audio(FeaturedAyah ayah) =>
      _getFeatured.audio(ayah);
}

/// A juz to read, verse by verse.
class JuzReaderCubit extends HubLoadCubit<JuzReading> {
  final GetJuzReadingUseCase _getJuz;
  int _juz = 1;

  JuzReaderCubit(this._getJuz);

  int get juz => _juz;

  Future<void> open(int juz) {
    _juz = juz.clamp(1, 30);
    return load();
  }

  @override
  Future<ApiResult<JuzReading>> fetch() => _getJuz(_juz);
}

/// A Madina mushaf page, word by word, turned page by page.
class MushafPageCubit extends HubLoadCubit<MushafPageWords> {
  static const int pageCount = 604;

  final GetMushafPageWordsUseCase _getPage;
  final SaveLastReadUseCase _saveLastRead;
  final RecordPageReadUseCase _recordPageRead;
  Timer? _readTimer;
  int _requests = 0;
  int _page = 1;

  MushafPageCubit(this._getPage, this._saveLastRead, this._recordPageRead);

  int get page => _page;

  Future<void> open(int page) {
    _page = page.clamp(1, pageCount);
    return load();
  }

  Future<void> nextPage() =>
      _page < pageCount ? open(_page + 1) : Future.value();

  Future<void> previousPage() => _page > 1 ? open(_page - 1) : Future.value();

  @override
  Future<void> load() async {
    _readTimer?.cancel();
    final request = ++_requests;
    final page = _page;
    await super.load();
    if (isClosed || request != _requests || state is! HubLoaded) return;
    unawaited(_saveLastRead(page));
    _readTimer = Timer(const Duration(seconds: 8), () {
      unawaited(_recordPageRead(page));
    });
  }

  @override
  Future<void> close() {
    _readTimer?.cancel();
    return super.close();
  }

  @override
  Future<ApiResult<MushafPageWords>> fetch() => _getPage(_page);
}

/// A surah's whole-surah file from every reciter, to pick one.
class SurahRecitationsCubit extends HubLoadCubit<SurahRecitations> {
  final GetSurahRecitationsUseCase _getRecitations;
  int _surah = 1;

  SurahRecitationsCubit(this._getRecitations);

  Future<void> open(int surah) {
    _surah = surah;
    return load();
  }

  @override
  Future<ApiResult<SurahRecitations>> fetch() => _getRecitations(_surah);
}
