import 'package:mishkat_almasabih/core/networking/api_result.dart';

import 'package:mishkat_almasabih/features/daily_ayah/domain/usecases/get_daily_ayahs_use_case.dart';

import '../entities/hub_audio.dart';
import '../entities/hub_catalog.dart';
import '../entities/hub_reading.dart';
import '../repos/quran_hub_repos.dart';

class GetQuranLibraryInfoUseCase {
  final QuranHubRepo _repo;

  GetQuranLibraryInfoUseCase(this._repo);

  Future<ApiResult<QuranLibraryInfo>> call() => _repo.getLibraryInfo();
}

class GetHubSurahsUseCase {
  final QuranHubRepo _repo;

  GetHubSurahsUseCase(this._repo);

  Future<ApiResult<List<HubSurah>>> call() => _repo.getSurahs();
}

class GetHubRecitersUseCase {
  final QuranHubRepo _repo;

  GetHubRecitersUseCase(this._repo);

  Future<ApiResult<List<HubReciter>>> call() => _repo.getReciters();
}

class GetFeaturedAyahUseCase {
  final GetDailyAyahsUseCase _getDailyAyahs;
  final QuranHubRepo _repo;

  GetFeaturedAyahUseCase(this._getDailyAyahs, this._repo);

  Future<ApiResult<FeaturedAyah>> call() async {
    final daily = await _getDailyAyahs(from: DateTime.now(), days: 1);
    return switch (daily) {
      ApiFailure(:final failure) => ApiResult.failure(failure),
      ApiSuccess(:final data) => ApiResult.success(
        FeaturedAyah(
          surahNumber: data.single.surah.number,
          surahNameArabic: data.single.surah.nameArabic,
          surahNameEnglish: data.single.surah.nameEnglish,
          verse: HubVerse(
            verseKey: '${data.single.surah.number}:${data.single.ayah.number}',
            surahNumber: data.single.surah.number,
            ayah: data.single.ayah.number,
            arabic: data.single.ayah.text,
          ),
        ),
      ),
    };
  }

  Future<ApiResult<List<ReciterAyahAudio>>> audio(FeaturedAyah ayah) =>
      _repo.getAyahRecitations(ayah.surahNumber, ayah.verse.ayah);
}

class GetSurahReadingUseCase {
  final QuranHubRepo _repo;

  GetSurahReadingUseCase(this._repo);

  Future<ApiResult<SurahReading>> call(
    int surah, {
    required QuranScript script,
    int? reciterId,
  }) => _repo.getSurahReading(surah, script: script, reciterId: reciterId);
}

class GetAyahDetailUseCase {
  final QuranHubRepo _repo;

  GetAyahDetailUseCase(this._repo);

  Future<ApiResult<AyahDetail>> call(
    int surah,
    int ayah, {
    QuranScript script = QuranScript.uthmani,
  }) => _repo.getAyahDetail(surah, ayah, script: script);
}

class GetJuzReadingUseCase {
  final QuranHubRepo _repo;

  GetJuzReadingUseCase(this._repo);

  Future<ApiResult<JuzReading>> call(int juz) => _repo.getJuz(juz);
}

class GetMushafPageWordsUseCase {
  final QuranHubRepo _repo;

  GetMushafPageWordsUseCase(this._repo);

  Future<ApiResult<MushafPageWords>> call(int page) =>
      _repo.getMushafPage(page);
}

class GetSurahRecitationsUseCase {
  final QuranHubRepo _repo;

  GetSurahRecitationsUseCase(this._repo);

  Future<ApiResult<SurahRecitations>> call(int surah) =>
      _repo.getSurahRecitations(surah);
}

class GetAyahRecitationsUseCase {
  final QuranHubRepo _repo;

  GetAyahRecitationsUseCase(this._repo);

  Future<ApiResult<List<ReciterAyahAudio>>> call(int surah, int ayah) =>
      _repo.getAyahRecitations(surah, ayah);
}
