import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/helpers/functions.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/hadith_details/domain/entities/book_hadith.dart';
import 'package:mishkat_almasabih/features/hadith_details/domain/usecases/get_book_hadith_use_case.dart';

part 'book_hadith_link_state.dart';

/// Loads the library book hadith a shared link points to.
class BookHadithLinkCubit extends Cubit<BookHadithLinkState> {
  final GetBookHadithUseCase _getBookHadith;

  BookHadithLinkCubit(this._getBookHadith)
    : super(const BookHadithLinkLoading());

  Future<void> load({
    required String bookSlug,
    required String chapterNumber,
    required String hadithNumber,
  }) async {
    emit(const BookHadithLinkLoading());
    final result = await _getBookHadith(
      bookSlug: bookSlug,
      chapterNumber: chapterNumber,
      hadithNumber: hadithNumber,
      // The rule the chapter screen opens a book's hadiths by.
      isLocal: checkBookSlug(bookSlug),
    );
    if (isClosed) return;
    emit(switch (result) {
      ApiSuccess(:final data) => BookHadithLinkLoaded(data),
      ApiFailure(:final failure) => BookHadithLinkError(failure.message),
    });
  }
}
