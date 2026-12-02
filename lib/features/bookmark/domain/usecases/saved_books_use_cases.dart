import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../repos/saved_books_repo.dart';

class GetSavedBooksUseCase {
  const GetSavedBooksUseCase(this._repo);

  final SavedBooksRepo _repo;

  Future<ApiResult<List<SavedBook>>> call() => _repo.getBooks();
}

class SetBookSavedUseCase {
  const SetBookSavedUseCase(this._repo);

  final SavedBooksRepo _repo;

  Future<ApiResult<void>> call(SavedBook book, bool saved) =>
      _repo.setSaved(book, saved);
}
