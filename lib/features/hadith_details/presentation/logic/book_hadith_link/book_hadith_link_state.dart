part of 'book_hadith_link_cubit.dart';

sealed class BookHadithLinkState {
  const BookHadithLinkState();
}

final class BookHadithLinkLoading extends BookHadithLinkState {
  const BookHadithLinkLoading();
}

final class BookHadithLinkLoaded extends BookHadithLinkState {
  final BookHadith hadith;

  const BookHadithLinkLoaded(this.hadith);
}

final class BookHadithLinkError extends BookHadithLinkState {
  final String message;

  const BookHadithLinkError(this.message);
}
