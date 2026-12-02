import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/repos/saved_books_repo.dart';

class SavedBooksRepoImpl implements SavedBooksRepo {
  static const _prefix = 'saved_hadith_book.';

  @override
  Future<ApiResult<List<SavedBook>>> getBooks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final books = [
        for (final key in prefs.getKeys())
          if (key.startsWith(_prefix))
            if (prefs.get(key) case final String title)
              SavedBook(slug: key.substring(_prefix.length), title: title),
      ]..sort((a, b) => a.title.compareTo(b.title));
      return ApiResult.success(books);
    } catch (_) {
      return const ApiResult.failure(CacheFailure());
    }
  }

  @override
  Future<ApiResult<void>> setSaved(SavedBook book, bool saved) async {
    try {
      final key = '$_prefix${book.slug}';
      final prefs = await SharedPreferences.getInstance();
      final written =
          await (saved ? prefs.setString(key, book.title) : prefs.remove(key));
      if (written) return const ApiResult.success(null);
      await prefs.reload();
      return const ApiResult.failure(CacheFailure());
    } catch (_) {
      return const ApiResult.failure(CacheFailure());
    }
  }
}
