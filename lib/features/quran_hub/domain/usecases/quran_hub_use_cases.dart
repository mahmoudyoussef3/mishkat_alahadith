import 'package:mishkat_almasabih/core/networking/api_result.dart';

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
  final QuranHubRepo _repo;

  GetFeaturedAyahUseCase(this._repo);

  Future<ApiResult<FeaturedAyah>> call() => _repo.getRandomAyah();
}

class GetSurahReadingUseCase {
  final QuranHubRepo _repo;

  GetSurahReadingUseCase(this._repo);

  Future<ApiResult<SurahReading>> call(
    int surah, {
    required QuranScript script,
    required QuranTranslation translation,
    int? reciterId,
  }) => _repo.getSurahReading(
    surah,
    script: script,
    translation: translation,
    reciterId: reciterId,
  );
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

/// Verses mentioning a query. A query shorter than [minLength] (after
/// trimming) is not sent: it would match half the Quran.
class SearchHubQuranUseCase {
  static const int minLength = 2;

  final QuranHubRepo _repo;

  SearchHubQuranUseCase(this._repo);

  Future<ApiResult<HubSearchResults>> call(
    String query, {
    QuranTranslation? translation,
    int limit = 50,
  }) async {
    final trimmed = query.trim();
    if (trimmed.length < minLength) {
      return ApiResult.success(HubSearchResults(query: trimmed, hits: const []));
    }
    return _repo.search(trimmed, translation: translation, limit: limit);
  }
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

class GetAyahWordsUseCase {
  final QuranHubRepo _repo;

  GetAyahWordsUseCase(this._repo);

  Future<ApiResult<AyahWords>> call(int surah, int ayah) =>
      _repo.getAyahWords(surah, ayah);
}

class GetSurahWordsUseCase {
  final QuranHubRepo _repo;

  GetSurahWordsUseCase(this._repo);

  Future<ApiResult<SurahWords>> call(int surah) => _repo.getSurahWords(surah);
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
