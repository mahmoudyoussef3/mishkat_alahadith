import 'package:mishkat_almasabih/core/networking/api_result.dart';

class SavedBook {
  const SavedBook({required this.slug, required this.title});

  final String slug;
  final String title;
}

abstract interface class SavedBooksRepo {
  Future<ApiResult<List<SavedBook>>> getBooks();
  Future<ApiResult<void>> setSaved(SavedBook book, bool saved);
}
