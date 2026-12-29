import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../../../domain/repos/saved_books_repo.dart';
import '../../../domain/usecases/saved_books_use_cases.dart';

enum BookSaveState { loading, unavailable, unsaved, saved }

class BookSaveCubit extends Cubit<BookSaveState> {
  BookSaveCubit(this._getBooks, this._setSaved) : super(BookSaveState.loading);

  final GetSavedBooksUseCase _getBooks;
  final SetBookSavedUseCase _setSaved;

  Future<void> load(SavedBook book) async {
    emit(BookSaveState.loading);
    final result = await _getBooks();
    if (isClosed) return;
    emit(
      result.when(
        success:
            (books) =>
                books.any((b) => b.slug == book.slug)
                    ? BookSaveState.saved
                    : BookSaveState.unsaved,
        failure: (_) => BookSaveState.unavailable,
      ),
    );
  }

  Future<bool> toggle(SavedBook book) async {
    final previous = state;
    if (previous == BookSaveState.loading) return true;
    if (previous == BookSaveState.unavailable) {
      await load(book);
      return state != BookSaveState.unavailable;
    }
    emit(BookSaveState.loading);
    final saved = previous != BookSaveState.saved;
    final result = await _setSaved(book, saved);
    final success = result is ApiSuccess;
    if (!isClosed) {
      emit(
        success
            ? (saved ? BookSaveState.saved : BookSaveState.unsaved)
            : previous,
      );
    }
    return success;
  }
}
