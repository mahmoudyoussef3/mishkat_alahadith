import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/azkar/domain/entities/azkar_category.dart';
import 'package:mishkat_almasabih/features/azkar/domain/usecases/get_azkar_catalog_use_case.dart';
import 'package:mishkat_almasabih/features/azkar/domain/usecases/get_favorite_azkar_use_case.dart';
import 'package:mishkat_almasabih/features/quran/domain/entities/quran_bookmark.dart';
import 'package:mishkat_almasabih/features/quran/domain/entities/quran_surah.dart';
import 'package:mishkat_almasabih/features/quran/domain/usecases/get_quran_bookmarks_use_case.dart';
import 'package:mishkat_almasabih/features/quran/domain/usecases/get_surahs_use_case.dart';
import 'package:mishkat_almasabih/features/quran/domain/usecases/remove_quran_bookmark_use_case.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/entities/hub_listening.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/usecases/quran_hub_preferences_use_cases.dart';

import '../../../domain/repos/saved_books_repo.dart';
import '../../../domain/usecases/saved_books_use_cases.dart';

typedef SavedLibrary =
    ({
      ApiResult<List<SavedBook>> books,
      ApiResult<List<QuranBookmark>> quran,
      ApiResult<List<QuranSurah>> surahs,
      ApiResult<List<AzkarCategory>> azkar,
    });

class SavedLibraryCubit extends Cubit<SavedLibrary?> {
  SavedLibraryCubit(
    this._getBooks,
    this._setBookSaved,
    this._getQuran,
    this._removeQuran,
    this._getListenPreferences,
    this._getSurahs,
    this._getAzkar,
    this._getFavoriteAzkar,
  ) : super(null);

  final GetSavedBooksUseCase _getBooks;
  final SetBookSavedUseCase _setBookSaved;
  final GetQuranBookmarksUseCase _getQuran;
  final RemoveQuranBookmarkUseCase _removeQuran;
  final GetListenPreferencesUseCase _getListenPreferences;
  final GetSurahsUseCase _getSurahs;
  final GetAzkarCatalogUseCase _getAzkar;
  final GetFavoriteAzkarUseCase _getFavoriteAzkar;
  int _loadId = 0;

  Future<void> load() async {
    if (isClosed) return;
    final id = ++_loadId;
    final (books, quran, surahs, azkar) =
        await (
          _getBooks(),
          _getQuran(),
          _favoriteSurahs(),
          _favoriteAzkar(),
        ).wait;
    if (!isClosed && id == _loadId) {
      emit((books: books, quran: quran, surahs: surahs, azkar: azkar));
    }
  }

  Future<bool> removeBook(SavedBook book) =>
      _remove(_setBookSaved(book, false));

  Future<bool> removeQuran(QuranBookmark bookmark) =>
      _remove(_removeQuran(bookmark));

  Future<bool> _remove(Future<ApiResult<void>> operation) async {
    if (await operation is ApiFailure) return false;
    await load();
    return true;
  }

  Future<ApiResult<List<QuranSurah>>> _favoriteSurahs() async {
    final preferences = await _getListenPreferences();
    if (preferences case ApiFailure(:final failure)) {
      return ApiResult.failure(failure);
    }
    final ids =
        (preferences as ApiSuccess<ListenPreferences>).data.favoriteSurahs;
    if (ids.isEmpty) return const ApiResult.success([]);
    return (await _getSurahs()).when(
      success:
          (surahs) => ApiResult.success([
            for (final id in ids)
              if (QuranSurah.numbered(surahs, id) case final surah?) surah,
          ]),
      failure: ApiResult.failure,
    );
  }

  Future<ApiResult<List<AzkarCategory>>> _favoriteAzkar() async {
    final favorites = await _getFavoriteAzkar();
    if (favorites case ApiFailure(:final failure)) {
      return ApiResult.failure(failure);
    }
    final ids = (favorites as ApiSuccess<List<int>>).data;
    if (ids.isEmpty) return const ApiResult.success([]);
    return (await _getAzkar()).when(
      success: (categories) {
        final byId = {for (final category in categories) category.id: category};
        return ApiResult.success([
          for (final id in ids)
            if (byId[id] case final category?) category,
        ]);
      },
      failure: ApiResult.failure,
    );
  }
}
