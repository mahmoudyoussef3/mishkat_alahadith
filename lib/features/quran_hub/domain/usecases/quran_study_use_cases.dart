import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/hub_study.dart';
import '../repos/quran_hub_repos.dart';

class GetMutashabihatOverviewUseCase {
  final QuranStudyRepo _repo;

  GetMutashabihatOverviewUseCase(this._repo);

  Future<ApiResult<MutashabihatOverview>> call() =>
      _repo.getMutashabihatOverview();
}

class GetRandomMutashabihUseCase {
  final QuranStudyRepo _repo;

  GetRandomMutashabihUseCase(this._repo);

  Future<ApiResult<MutashabihEntry>> call() => _repo.getRandomMutashabih();
}

class GetSurahMutashabihatUseCase {
  static const int pageSize = 20;

  final QuranStudyRepo _repo;

  GetSurahMutashabihatUseCase(this._repo);

  Future<ApiResult<MutashabihatPage>> call(int surah, {int page = 1}) =>
      _repo.getSurahMutashabihat(surah, page: page, limit: pageSize);
}

class GetAyahMutashabihatUseCase {
  final QuranStudyRepo _repo;

  GetAyahMutashabihatUseCase(this._repo);

  Future<ApiResult<MutashabihEntry?>> call(int surah, int ayah) =>
      _repo.getAyahMutashabihat(surah, ayah);
}

class GetTafsirSourcesUseCase {
  final QuranStudyRepo _repo;

  GetTafsirSourcesUseCase(this._repo);

  /// The Arabic sources only: the app is in Arabic.
  Future<ApiResult<List<TafsirSource>>> call() async {
    final result = await _repo.getTafsirSources();
    return switch (result) {
      ApiSuccess(:final data) => ApiResult.success([
        ...data.where((s) => s.isArabic),
      ]),
      ApiFailure() => result,
    };
  }
}

class GetAyahTafsirUseCase {
  final QuranStudyRepo _repo;

  GetAyahTafsirUseCase(this._repo);

  /// Every Arabic source when [sourceKey] is null; the app is in Arabic.
  Future<ApiResult<List<AyahTafsir>>> call(
    int surah,
    int ayah, {
    String? sourceKey,
  }) async {
    final result = await _repo.getAyahTafsir(surah, ayah, sourceKey: sourceKey);
    return switch (result) {
      ApiSuccess(:final data) => ApiResult.success([
        ...data.where((t) => t.source.isArabic),
      ]),
      ApiFailure() => result,
    };
  }
}

class GetSurahTafsirUseCase {
  final QuranStudyRepo _repo;

  GetSurahTafsirUseCase(this._repo);

  Future<ApiResult<SurahTafsir>> call(int surah, String sourceKey) =>
      _repo.getSurahTafsir(surah, sourceKey);
}
