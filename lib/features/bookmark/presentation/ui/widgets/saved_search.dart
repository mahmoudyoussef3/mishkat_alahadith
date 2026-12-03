import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/helpers/functions.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/bookmark/domain/entities/user_bookmark.dart';
import 'package:mishkat_almasabih/features/bookmark/presentation/logic/saved_library/saved_library_cubit.dart';

class SavedSearch {
  SavedSearch(String query)
    : _terms =
          _normalize(
            query,
          ).split(' ').where((term) => term.isNotEmpty).toList();

  static final _separators = RegExp(r'[^\p{L}\p{N}\p{M}]+', unicode: true);

  static String _normalize(String text) =>
      toWesternDigits(normalizeArabic(text)).replaceAll(_separators, ' ');

  final List<String> _terms;

  bool get isActive => _terms.isNotEmpty;

  bool matches(Iterable<Object?> fields) {
    if (!isActive) return true;
    final text = _normalize(fields.whereType<Object>().join(' '));
    return _terms.every(text.contains);
  }

  bool matchesBookmark(UserBookmark bookmark) => matches([
    bookmark.hadithText,
    bookmark.hadithTextEn,
    bookmark.hadithTextUr,
    bookmark.notes,
    bookmark.bookName,
    bookmark.bookNameEn,
    bookmark.bookNameUr,
    bookmark.bookSlug,
    bookmark.chapterName,
    bookmark.chapterNameEn,
    bookmark.chapterNameUr,
    bookmark.chapterNumber,
    bookmark.hadithNumber,
    bookmark.hadithId,
    bookmark.collection,
    bookmark.type == 'hadith' ? 'حديث' : 'باب',
  ]);

  ApiResult<List<T>> _filter<T>(
    ApiResult<List<T>> result,
    Iterable<Object?> Function(T) fields,
  ) => result.when(
    success:
        (items) => ApiResult.success(
          items.where((item) => matches(fields(item))).toList(),
        ),
    failure: ApiResult.failure,
  );

  SavedLibrary filterLibrary(SavedLibrary library) {
    if (!isActive) return library;
    return (
      books: _filter(library.books, (book) => [book.title, book.slug]),
      quran: _filter(
        library.quran,
        (bookmark) => [
          bookmark.surahName,
          'صفحة',
          bookmark.page,
          if (!bookmark.isPageBookmark) ...['آية', bookmark.ayahNumber],
        ],
      ),
      surahs: _filter(
        library.surahs,
        (surah) => ['سورة', surah.nameArabic, surah.number],
      ),
      azkar: _filter(library.azkar, (category) => [category.title]),
    );
  }
}
