import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/category_books.dart';
import '../entities/library_statistics.dart';

/// UmmahAPI: ALREADY IMPLEMENTED here, from the app's own hadith backend —
/// the counterpart of `GET /api/hadith/collections` and
/// `/api/hadith/{collection}`. The UmmahAPI collections, with English
/// translations, live in `features/hadith_explorer`.
abstract class LibraryRepo {
  Future<CategoryBooks?> getCachedCategoryBooks(String categoryId);

  Future<ApiResult<CategoryBooks>> getCategoryBooks(String categoryId);

  Future<LibraryStatistics?> getCachedStatistics();

  Future<ApiResult<LibraryStatistics>> getStatistics();
}
