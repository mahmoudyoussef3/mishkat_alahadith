import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/hub_listening.dart';
import '../repos/quran_hub_repos.dart';

class GetListenPreferencesUseCase {
  final QuranHubPreferencesRepo _repo;

  GetListenPreferencesUseCase(this._repo);

  Future<ApiResult<ListenPreferences>> call() => _repo.getListenPreferences();
}

class SaveListenPreferencesUseCase {
  final QuranHubPreferencesRepo _repo;

  SaveListenPreferencesUseCase(this._repo);

  Future<ApiResult<void>> call(ListenPreferences preferences) =>
      _repo.saveListenPreferences(preferences);
}

/// Adds [surah] to the favourites, or takes it out, and keeps the result.
class ToggleFavoriteSurahUseCase {
  final QuranHubPreferencesRepo _repo;

  ToggleFavoriteSurahUseCase(this._repo);

  Future<ApiResult<ListenPreferences>> call(
    ListenPreferences current,
    int surah,
  ) async {
    final favorites = [...current.favoriteSurahs];
    if (!favorites.remove(surah)) favorites.insert(0, surah);
    final updated = current.copyWith(favoriteSurahs: favorites);
    final saved = await _repo.saveListenPreferences(updated);
    return switch (saved) {
      ApiSuccess() => ApiResult.success(updated),
      ApiFailure(:final failure) => ApiResult.failure(failure),
    };
  }
}

class GetReadingPreferencesUseCase {
  final QuranHubPreferencesRepo _repo;

  GetReadingPreferencesUseCase(this._repo);

  Future<ApiResult<ReadingPreferences>> call() =>
      _repo.getReadingPreferences();
}

class SaveReadingPreferencesUseCase {
  final QuranHubPreferencesRepo _repo;

  SaveReadingPreferencesUseCase(this._repo);

  Future<ApiResult<void>> call(ReadingPreferences preferences) =>
      _repo.saveReadingPreferences(preferences);
}
